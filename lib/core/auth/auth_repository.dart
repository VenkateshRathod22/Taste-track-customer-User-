import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../config/app_config_controller.dart';
import '../i18n/l10n.dart';
import '../models/auth_user.dart';
import '../../features/cart/controllers/cart_controller.dart';
import '../../features/notifications/data/inbox_controller.dart';
import '../../features/patients/controllers/patient_controller.dart';
import '../../features/wallet/controllers/wallet_controller.dart';
import '../../features/home/controllers/home_controller.dart';
import '../../features/parcel/controllers/parcel_controller.dart';
import '../../features/screens/data/screen_services.dart';
import '../controllers/main_shell_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/phone_verification_session.dart';
import '../network/api_client.dart';
import '../network/api_exception.dart';
import '../network/token_renewal.dart';
import 'firebase_auth_service.dart';
import '../notifications/notification_service.dart';
import 'session_store.dart';

class AuthRepository extends GetxController {
  AuthRepository({
    required SessionStore sessionStore,
    ApiClient? apiClient,
    FirebaseAuthService? firebaseAuth,
  })  : _sessionStore = sessionStore,
        _api = apiClient ?? ApiClient(token: sessionStore.accessToken),
        _firebaseAuth = firebaseAuth ?? FirebaseAuthService();

  final SessionStore _sessionStore;
  final ApiClient _api;
  final FirebaseAuthService _firebaseAuth;

  bool get onboardingComplete => _sessionStore.onboardingComplete;
  String? get accessToken => _sessionStore.accessToken;
  AuthUser? get user => _sessionStore.user;
  bool get isLoggedIn => accessToken != null && user != null;
  bool get requiresLocation =>
      isLoggedIn && !(user?.hasDefaultAddress ?? false);

  /// Signed out but with a delivery location picked: can browse and fill a
  /// cart; sign-in is asked for at checkout (guest mode).
  bool get canBrowseAsGuest =>
      !isLoggedIn && _sessionStore.zoneJson != null;

  /// Remembers a signed-out customer's browsing address (see
  /// [SessionStore.guestAddress]).
  Future<void> saveGuestAddress({
    required String line1,
    required String city,
    String label = 'Home',
    String? line2,
    String? state,
    String? postalCode,
    String? country,
    required double lat,
    required double lng,
  }) =>
      _sessionStore.saveGuestAddress({
        'label': label,
        'line1': line1,
        'line2': line2,
        'city': city,
        'state': state,
        'postal_code': postalCode,
        'country': country,
        'lat': lat,
        'lng': lng,
      });

  /// After a guest signs in: saves their browsing address as the account's
  /// default when the account has none, so checkout delivers where they
  /// were shopping. Returns the updated user, or null when nothing was
  /// saved (already has a default, or no guest address).
  Future<AuthUser?> adoptGuestAddress() async {
    final current = user;
    final guest = _sessionStore.guestAddress;
    if (current == null || guest == null) return null;
    if (current.hasDefaultAddress) {
      await _sessionStore.saveGuestAddress(null);
      return null;
    }
    final lat = (guest['lat'] as num?)?.toDouble();
    final lng = (guest['lng'] as num?)?.toDouble();
    final line1 = (guest['line1'] as String?)?.trim() ?? '';
    final city = (guest['city'] as String?)?.trim() ?? '';
    if (lat == null || lng == null || line1.isEmpty) return null;
    final updated = await saveAddress(
      label: (guest['label'] as String?) ?? 'Home',
      line1: line1,
      line2: guest['line2'] as String?,
      city: city.isNotEmpty ? city : line1,
      state: guest['state'] as String?,
      postalCode: guest['postal_code'] as String?,
      country: guest['country'] as String?,
      lat: lat,
      lng: lng,
    );
    await _sessionStore.saveGuestAddress(null);
    return updated;
  }

  Future<void> markOnboardingComplete() async {
    await _sessionStore.setOnboardingComplete(true);
    update();
  }

  /// [onLateSignIn] / [onLateError] report an Android SMS auto-verify that
  /// lands after the code screen is already showing: the app login is
  /// finished here (token exchange) so the customer isn't left typing a
  /// code Firebase already used.
  Future<PhoneVerificationResult> startPhoneVerification({
    required String phoneDigits,
    String countryCode = '1',
    int? forceResendingToken,
    void Function(AuthUser user)? onLateSignIn,
    void Function(Object error)? onLateError,
  }) async {
    final result = await _firebaseAuth.startPhoneVerification(
      phoneDigits: phoneDigits,
      countryCode: countryCode,
      forceResendingToken: forceResendingToken,
      onLateAutoVerified: () async {
        try {
          onLateSignIn?.call(await _exchangeFirebaseToken());
        } catch (error) {
          onLateError?.call(error);
        }
      },
      onLateAutoVerifyFailed: onLateError,
    );

    if (result.autoVerified) {
      final authUser = await _exchangeFirebaseToken();
      return PhoneVerificationResult.completed(authUser);
    }

    return result;
  }

  Future<AuthUser> confirmPhoneVerification({
    required String verificationId,
    required String smsCode,
  }) async {
    await _firebaseAuth.confirmPhoneCode(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return _exchangeFirebaseToken();
  }

  Future<AuthUser> signInWithGoogle() async {
    await _firebaseAuth.signInWithGoogle();
    return _exchangeFirebaseToken();
  }

  Future<AuthUser> signInWithApple() async {
    final fullName = await _firebaseAuth.signInWithApple();
    return _exchangeFirebaseToken(displayName: fullName);
  }

  /// Hidden on Android, where Sign in with Apple has no native sheet.
  bool get appleSignInAvailable => FirebaseAuthService.appleSignInAvailable;

  /// [displayName]: the name Apple shares once, on the first authorisation.
  ///
  /// A refused exchange (banned, wrong app, phone/email used by another
  /// account) signs Firebase and Google out again, so the next attempt can
  /// pick a different number or Google account instead of silently reusing
  /// the one the server just refused.
  Future<AuthUser> _exchangeFirebaseToken({String? displayName}) async {
    try {
      return await _completeExchange(displayName: displayName);
    } catch (_) {
      await _firebaseAuth.signOut();
      rethrow;
    }
  }

  Future<AuthUser> _completeExchange({String? displayName}) async {
    final idToken = await _firebaseAuth.getIdToken(forceRefresh: true);
    final response = await _api.post(
      '/api/auth/firebase',
      body: {
        'id_token': idToken,
        'device_name': _deviceName(),
        'role': 'customer',
        if (displayName != null && displayName.isNotEmpty)
          'display_name': displayName,
      },
    );

    final data = response['data'] as Map<String, dynamic>;
    final token = data['access_token'] as String;
    final userJson =
        Map<String, dynamic>.from(data['user'] as Map<String, dynamic>)
          ..['is_new_user'] = data['is_new_user'] ?? false;
    final authUser = AuthUser.fromJson(userJson);

    _api.setToken(token);
    // A different account may have used this device before; never let its
    // cart, inbox or family members leak into this session.
    final previous = _sessionStore.user;
    if (previous != null && previous.id != authUser.id) await _clearUserData();
    await _sessionStore.saveSession(token: token, user: authUser);
    update();

    // Patients load once at app start — reload now that there is a user.
    if (Get.isRegistered<PatientController>()) {
      unawaited(Get.find<PatientController>().load());
    }

    if (Get.isRegistered<NotificationService>()) {
      final push = Get.find<NotificationService>();
      // Not awaited: a slow FCM/APNs answer must not hold the sign-in.
      if (push.pushEnabled) unawaited(push.registerCurrentToken());
    }

    return authUser;
  }

  /// Firebase errors that say "try again later" rather than "this user can't
  /// sign in": renewal is deferred and the session kept.
  static const _transientFirebaseCodes = {
    'network-request-failed',
    'too-many-requests',
    'internal-error',
    'unknown',
  };

  /// Silent renewal after a 401 (installed as [ApiClient.tokenRenewal] in
  /// AppBinding): trades a fresh Firebase ID token for a new API token with
  /// the same payload sign-in uses. Nothing else about the session changes —
  /// same user, same role, cart and inbox untouched.
  ///
  /// Returns the new token, or null when the customer has to sign in again
  /// (no Firebase user, Firebase refused, the server refused — banned,
  /// suspended, invalid token). Throws [TokenRenewalDeferred] when it can't
  /// tell right now (offline, 5xx, throttled), so the session survives.
  Future<String?> renewSession(String staleToken) async {
    if (_loggingOut || accessToken == null) return null;

    final String idToken;
    try {
      idToken = await _firebaseAuth.getIdToken(forceRefresh: true);
    } on FirebaseAuthException catch (error) {
      if (_transientFirebaseCodes.contains(error.code)) {
        throw TokenRenewalDeferred(error);
      }
      return null;
    }

    final Map<String, dynamic> response;
    try {
      response = await _api.post(
        '/api/auth/firebase',
        body: {
          'id_token': idToken,
          'device_name': _deviceName(),
          'role': 'customer',
        },
      );
    } on ApiException catch (error) {
      final status = error.statusCode ?? 0;
      if (status == 429 || status >= 500) throw TokenRenewalDeferred(error);
      return null;
    } catch (error) {
      // No answer at all (offline, timeout).
      throw TokenRenewalDeferred(error);
    }

    final data = response['data'];
    if (data is! Map) return null;
    final token = data['access_token'];
    final userJson = data['user'];
    if (token is! String || token.isEmpty || userJson is! Map) return null;
    final authUser = AuthUser.fromJson(Map<String, dynamic>.from(userJson));

    // Signed out (or into another account) while this was in flight: the
    // new token belongs to nobody — don't resurrect the old session, and
    // don't let the waiting requests retry as someone else.
    if (_loggingOut || accessToken == null) return null;
    if (accessToken != staleToken) {
      throw const TokenRenewalDeferred(StaleSessionToken());
    }
    // Same Firebase user must mean the same account; anything else is a
    // reason to start over rather than mix two customers' data.
    final previous = user;
    if (previous != null && previous.id != authUser.id) return null;

    _api.setToken(token);
    // Keep the flags only sign-in knows about.
    await _sessionStore.saveSession(
      token: token,
      user: previous == null
          ? authUser
          : authUser.copyWith(isNewUser: previous.isNewUser),
    );
    update();

    // The backend keeps one push token per user, but re-register so it is
    // tied to the live session exactly as after a sign-in.
    if (Get.isRegistered<NotificationService>()) {
      final push = Get.find<NotificationService>();
      if (push.pushEnabled) unawaited(push.registerCurrentToken());
    }
    return token;
  }

  Future<AuthUser> refreshUser() async {
    final response = await _api.get('/api/auth/me', auth: true);
    final authUser =
        AuthUser.fromJson(response['data'] as Map<String, dynamic>);
    await _sessionStore.saveUser(authUser);
    update();
    return authUser;
  }

  /// Uploads a profile photo and returns its public URL; pass it to
  /// [updateProfile] as `avatar`.
  Future<String> uploadAvatar(Uint8List bytes, String filename) =>
      _api.uploadFile(bytes, filename, 'avatars');

  /// Pass [clearEmail] to remove the saved email — a null [email] alone
  /// means "leave it as it is".
  Future<AuthUser> updateProfile({
    String? name,
    String? email,
    String? avatar,
    bool clearEmail = false,
    bool? marketingPushOptIn,
  }) async {
    final body = <String, dynamic>{
      if (name != null) 'name': name,
      if (clearEmail) 'email': null else if (email != null) 'email': email,
      if (avatar != null) 'avatar': avatar,
      if (marketingPushOptIn != null)
        'marketing_push_opt_in': marketingPushOptIn,
    };

    final response = await _api.patch('/api/profile', auth: true, body: body);
    final authUser =
        AuthUser.fromJson(response['data'] as Map<String, dynamic>);
    await _sessionStore.saveUser(authUser);
    update();
    return authUser;
  }

  Future<AuthUser> saveAddress({
    required String label,
    required String line1,
    required String city,
    String? line2,
    String? state,
    String? postalCode,
    String? country,
    double? lat,
    double? lng,
    bool isDefault = true,
  }) async {
    final response = await _api.post(
      '/api/addresses',
      auth: true,
      body: {
        'label': label,
        'line1': line1,
        'line2': line2,
        'city': city,
        'state': state,
        'postal_code': postalCode,
        'country': country ?? AppConfigController.currentCountryCode,
        'lat': lat,
        'lng': lng,
        'is_default': isDefault,
      },
    );

    final data = response['data'] as Map<String, dynamic>;
    final authUser = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
    await _sessionStore.saveUser(authUser);
    update();
    return authUser;
  }

  // ------------------------------------------------- re-auth & linking

  /// Sign-in methods on this account's Firebase user (`phone`,
  /// `google.com`, `apple.com`).
  List<String> get signInProviders => _firebaseAuth.providerIds;

  /// Step one of "prove it's you" before deleting the account. Returns an
  /// SMS session for phone accounts (confirm with [confirmReauthentication]);
  /// Google / Apple accounts finish in their own sheet and get null.
  Future<PhoneVerificationSession?> startReauthentication() =>
      _firebaseAuth.startReauthentication();

  Future<void> confirmReauthentication({
    required String verificationId,
    required String smsCode,
  }) =>
      _firebaseAuth.confirmPhoneReauth(
          verificationId: verificationId, smsCode: smsCode);

  /// A Firebase ID token minted now — after [startReauthentication] its
  /// `auth_time` is recent enough for account deletion.
  Future<String> freshIdToken() => _firebaseAuth.getIdToken(forceRefresh: true);

  Future<AuthUser> linkGoogle() => _linkIdentity(
      (credential) => _firebaseAuth.linkGoogle(credential: credential));

  Future<AuthUser> linkApple() => _linkIdentity(
      (credential) => _firebaseAuth.linkApple(credential: credential));

  /// Sends the SMS for adding [phoneE164]. Null = Android verified it by
  /// itself and the number is linked already (call [finishPhoneLink]).
  Future<PhoneVerificationSession?> startPhoneLink(String phoneE164) =>
      _firebaseAuth.startPhoneLink(phoneE164);

  Future<AuthUser> confirmPhoneLink({
    required String verificationId,
    required String smsCode,
  }) async {
    await _firebaseAuth.confirmPhoneLink(
        verificationId: verificationId, smsCode: smsCode);
    return finishPhoneLink();
  }

  Future<AuthUser> finishPhoneLink() => _syncLinkedIdentity();

  /// Links on the Firebase side, then tells the server. When that Google /
  /// Apple identity already has its own (empty) account, the server is
  /// asked to release it and the link is retried once with the same
  /// credential.
  Future<AuthUser> _linkIdentity(
      Future<void> Function(AuthCredential? credential) link) async {
    try {
      await link(null);
    } on IdentityAlreadyInUse catch (conflict) {
      await _api.post('/api/auth/link', auth: true, body: {
        'id_token': await freshIdToken(),
        'link_id_token': conflict.otherIdToken,
      });
      await link(conflict.credential);
    }
    return _syncLinkedIdentity();
  }

  Future<AuthUser> _syncLinkedIdentity() async {
    final response = await _api.post('/api/auth/link', auth: true, body: {
      'id_token': await freshIdToken(),
    });
    final data = Map<String, dynamic>.from(response['data'] as Map);
    final authUser = AuthUser.fromJson(Map<String, dynamic>.from(data['user'] as Map))
        .copyWith(isNewUser: user?.isNewUser ?? false);
    await _sessionStore.saveUser(authUser);
    update();
    return authUser;
  }

  /// True while [logout] runs, so a 401 from its own clean-up calls (the
  /// token may already be dead) doesn't trigger a second, competing sign-out.
  bool _loggingOut = false;
  bool get isLoggingOut => _loggingOut;

  /// The server rejected the token: drop everything tied to it locally.
  Future<void> clearStaleSession() async {
    _api.setToken(null);
    await _sessionStore.clearSession();
    await _clearUserData();
    // The dead session couldn't unregister this device: drop the FCM token
    // locally so it stops receiving the old account's pushes.
    if (Get.isRegistered<NotificationService>()) {
      unawaited(Get.find<NotificationService>().deleteLocalToken());
    }
    try {
      await _firebaseAuth.signOut();
    } catch (_) {}
    update();
  }

  /// Never throws and never leaves the customer half signed in: the server
  /// calls are best effort (bounded by a timeout), the local sign-out always
  /// happens.
  Future<void> logout() async {
    _loggingOut = true;
    try {
      try {
        if (Get.isRegistered<NotificationService>()) {
          await Get.find<NotificationService>()
              .clearToken()
              .timeout(const Duration(seconds: 8));
        }
      } catch (_) {}
      try {
        await _api
            .delete('/api/auth/logout', auth: true)
            .timeout(const Duration(seconds: 8));
      } catch (_) {}

      await _firebaseAuth.signOut();
      _api.setToken(null);
      try {
        await _sessionStore.clearSession();
      } catch (_) {}
      try {
        await _clearUserData();
      } catch (_) {}
      update();
    } finally {
      _loggingOut = false;
    }
  }

  /// Everything that belongs to the signed-in customer rather than to the
  /// device. Shared by [logout] and [clearStaleSession] so the two can't
  /// drift apart. Device preferences (language, dark mode, push opt-out)
  /// survive on purpose.
  Future<void> _clearUserData() async {
    if (Get.isRegistered<CartController>()) {
      Get.find<CartController>().clearAll();
    }
    if (Get.isRegistered<InboxController>()) {
      Get.find<InboxController>().clear();
    }
    if (Get.isRegistered<PatientController>()) {
      Get.find<PatientController>().clear();
    }
    // Lazy + fenix: deleting it means the next account gets a fresh balance
    // and history instead of the previous customer's.
    if (Get.isRegistered<WalletController>()) {
      await Get.delete<WalletController>(force: true);
    }
    await _sessionStore.clearLocalRecentSearches();
    await _clearAccountScopedState();
  }

  /// The rest of what belongs to the account rather than the device: the
  /// copied coupon, closed announcements, the parcel shortcut, and the
  /// permanent shell / home controllers' state.
  Future<void> _clearAccountScopedState() async {
    try {
      final screens = ScreenServices.maybe;
      screens?.coupons?.clear();
      await screens?.dismissals.clear();
    } catch (_) {}
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(ParcelController.lastRequestKey);
    } catch (_) {}
    if (Get.isRegistered<ParcelController>()) {
      Get.find<ParcelController>().lastRequestId.value = null;
    }
    if (Get.isRegistered<MainShellController>()) {
      Get.find<MainShellController>().reset();
    }
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().resetForSignOut();
    }
  }

  /// Global 401 handler (see [ApiClient.onUnauthorized]): the token stopped
  /// working mid-session, so sign out locally and send the customer to
  /// sign-in rather than leaving every screen failing one by one.
  Future<void> handleUnauthorized() async {
    if (_loggingOut || accessToken == null) return;
    await clearStaleSession();
    onSessionExpired?.call();
  }

  /// Navigation after [handleUnauthorized]; set by AppBinding so this
  /// repository stays free of routing.
  void Function()? onSessionExpired;

  String _deviceName() {
    if (Platform.isIOS) return 'customer-ios';
    if (Platform.isAndroid) return 'customer-android';
    return 'customer-app';
  }

  String mapAuthError(Object error) {
    if (error is SignInWithAppleAuthorizationException) {
      return error.code == AuthorizationErrorCode.canceled
          ? l10n.authErrorSignInCancelled
          : l10n.authErrorGeneric;
    }

    if (error is ApiException) {
      switch (error.code) {
        case 'phone_in_use':
          return l10n.authLinkPhoneInUse;
        case 'email_in_use':
          return l10n.authLinkEmailInUse;
        case 'link_conflict':
          return l10n.authLinkConflict;
      }
      return error.message;
    }

    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'invalid-phone-number' => l10n.authErrorInvalidPhoneGeneric,
        'invalid-verification-code' => l10n.authErrorIncorrectCode,
        'session-expired' => l10n.authErrorCodeExpired,
        'too-many-requests' => l10n.authErrorTooManyAttempts,
        'sign_in_cancelled' => l10n.authErrorSignInCancelled,
        'account-exists-with-different-credential' =>
          l10n.authErrorAccountExists,
        'credential-already-in-use' => l10n.authLinkConflict,
        'provider-already-linked' => l10n.authLinkAlreadyLinked,
        'requires-recent-login' => l10n.accountDeleteReauthNeeded,
        // Setup diagnostics stay in English on purpose — they instruct the
        // developer wiring up Firebase, not the shopper.
        'internal-error' =>
          'Could not start phone verification. Do a full app rebuild after '
              'Info.plist changes. On simulator, add a test number in Firebase and '
              'run with --dart-define=FIREBASE_AUTH_TESTING=true. Real SMS needs '
              'Blaze billing.',
        'missing-client-identifier' =>
          'Firebase iOS config is incomplete. Enable Google sign-in in Firebase '
              'and re-download GoogleService-Info.plist.',
        'captcha-check-failed' =>
          'Phone verification check failed. Confirm URL schemes in Info.plist '
              'and re-download GoogleService-Info.plist from Firebase.',
        _ => error.message ?? l10n.authErrorGeneric,
      };
    }

    return error.toString().replaceFirst('ApiException: ', '');
  }
}
