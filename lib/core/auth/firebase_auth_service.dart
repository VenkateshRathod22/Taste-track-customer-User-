import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../models/phone_verification_session.dart';

/// Firebase linking refused the credential because it already has its own
/// Firebase user (usually an empty duplicate from one stray sign-in).
/// [otherIdToken] is that user's ID token, minted on a throwaway Firebase
/// app so the customer's own session is untouched; the server may release
/// the identity (POST /api/auth/link with `link_id_token`), after which
/// [credential] can be linked again.
class IdentityAlreadyInUse implements Exception {
  const IdentityAlreadyInUse({required this.otherIdToken, this.credential});

  final String otherIdToken;
  final AuthCredential? credential;
}

class FirebaseAuthService {
  FirebaseAuthService({FirebaseAuth? auth, GoogleSignIn? googleSignIn})
      : _authOverride = auth,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  final FirebaseAuth? _authOverride;
  final GoogleSignIn _googleSignIn;

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  /// Sign in with Apple only works natively on Apple platforms; Android would
  /// need a web redirect service the project doesn't run, so the button is
  /// hidden there rather than failing with a raw error.
  static bool get appleSignInAvailable =>
      !kIsWeb && (Platform.isIOS || Platform.isMacOS);

  /// Provider ids on the signed-in Firebase user (`phone`, `google.com`,
  /// `apple.com`) — which sign-in methods the account can use.
  List<String> get providerIds => _auth.currentUser?.providerData
          .map((info) => info.providerId)
          .toList(growable: false) ??
      const [];

  String? get currentPhoneNumber => _auth.currentUser?.phoneNumber;

  /// [onLateAutoVerified] fires when Android verifies the SMS on its own
  /// after the code screen is already showing (the returned future has
  /// completed with a session by then); the Firebase user is signed in.
  Future<PhoneVerificationResult> startPhoneVerification({
    required String phoneDigits,
    String countryCode = '1',
    int? forceResendingToken,
    void Function()? onLateAutoVerified,
    void Function(Object error)? onLateAutoVerifyFailed,
  }) =>
      _verifyPhone(
        phoneE164: '+$countryCode$phoneDigits',
        forceResendingToken: forceResendingToken,
        onCredential: _auth.signInWithCredential,
        onLateAutoVerified: onLateAutoVerified,
        onLateAutoVerifyFailed: onLateAutoVerifyFailed,
      );

  Future<PhoneVerificationResult> _verifyPhone({
    required String phoneE164,
    required Future<Object?> Function(PhoneAuthCredential credential)
        onCredential,
    int? forceResendingToken,
    void Function()? onLateAutoVerified,
    void Function(Object error)? onLateAutoVerifyFailed,
  }) async {
    final completer = Completer<PhoneVerificationResult>();

    await _auth.verifyPhoneNumber(
      phoneNumber: phoneE164,
      forceResendingToken: forceResendingToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        try {
          await onCredential(credential);
          if (!completer.isCompleted) {
            completer.complete(const PhoneVerificationResult.autoVerified());
          } else {
            onLateAutoVerified?.call();
          }
        } catch (error) {
          if (!completer.isCompleted) {
            completer.completeError(error);
          } else {
            onLateAutoVerifyFailed?.call(error);
          }
        }
      },
      verificationFailed: (error) {
        if (!completer.isCompleted) {
          completer.completeError(
            FirebaseAuthException(
              code: error.code,
              message: error.message ?? 'Phone verification failed.',
            ),
          );
        }
      },
      codeSent: (verificationId, resendToken) {
        if (!completer.isCompleted) {
          completer.complete(
            PhoneVerificationResult.session(
              PhoneVerificationSession(
                verificationId: verificationId,
                phoneE164: phoneE164,
                phoneMasked: _maskPhone(phoneE164),
                resendToken: resendToken,
              ),
            ),
          );
        }
      },
      codeAutoRetrievalTimeout: (_) {},
    );

    return completer.future;
  }

  Future<void> confirmPhoneCode({
    required String verificationId,
    required String smsCode,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    await _auth.signInWithCredential(credential);
  }

  Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      final provider = GoogleAuthProvider();
      await _auth.signInWithPopup(provider);
      return;
    }

    await _auth.signInWithCredential(await _googleCredential());
  }

  /// Returns the full name Apple shares on the FIRST authorisation only
  /// (later sign-ins carry none), so the caller can hand it to the server.
  /// The name is also saved on the Firebase user, so future ID tokens carry it.
  Future<String?> signInWithApple() async {
    final (credential, fullName) = await _appleCredential();
    final result = await _auth.signInWithCredential(credential);

    final user = result.user;
    if (fullName != null && user != null && (user.displayName ?? '').isEmpty) {
      try {
        await user.updateDisplayName(fullName);
      } catch (_) {
        // Cosmetic: the name still goes to the server with the exchange.
      }
    }
    return fullName;
  }

  // ------------------------------------------------------------ re-auth

  /// Proves the person holding the phone is the account owner again (needed
  /// before deleting the account). Phone accounts need an SMS code: this
  /// returns the session to confirm with [confirmPhoneReauth]; Google /
  /// Apple accounts re-authenticate in their own sheet and return null.
  Future<PhoneVerificationSession?> startReauthentication() async {
    final user = _requireUser();
    final providers = providerIds;

    if (providers.contains('google.com') && !kIsWeb) {
      await user.reauthenticateWithCredential(await _googleCredential());
      return null;
    }
    if (providers.contains('apple.com') && appleSignInAvailable) {
      final (credential, _) = await _appleCredential();
      await user.reauthenticateWithCredential(credential);
      return null;
    }

    final phone = user.phoneNumber;
    if (phone == null || phone.isEmpty) {
      throw FirebaseAuthException(code: 'requires-recent-login');
    }
    final result = await _verifyPhone(
      phoneE164: phone,
      onCredential: user.reauthenticateWithCredential,
    );
    return result.session;
  }

  Future<void> confirmPhoneReauth({
    required String verificationId,
    required String smsCode,
  }) async {
    await _requireUser().reauthenticateWithCredential(
      PhoneAuthProvider.credential(
          verificationId: verificationId, smsCode: smsCode),
    );
  }

  // ------------------------------------------------------------ linking

  /// Adds Google to the signed-in Firebase user. Throws
  /// [IdentityAlreadyInUse] when that Google account already has its own
  /// Firebase user.
  Future<void> linkGoogle({AuthCredential? credential}) async {
    await _link(credential ?? await _googleCredential());
  }

  Future<void> linkApple({AuthCredential? credential}) async {
    if (credential != null) return _link(credential);
    final (fresh, _) = await _appleCredential();
    await _link(fresh);
  }

  /// Sends the SMS for adding a phone number to the signed-in user. A
  /// returned session is confirmed with [confirmPhoneLink]; null means
  /// Android verified the number by itself and it is linked already.
  Future<PhoneVerificationSession?> startPhoneLink(String phoneE164) async {
    final user = _requireUser();
    final result = await _verifyPhone(
      phoneE164: phoneE164,
      onCredential: (credential) => user.linkWithCredential(credential),
    );
    return result.session;
  }

  Future<void> confirmPhoneLink({
    required String verificationId,
    required String smsCode,
  }) async {
    await _link(PhoneAuthProvider.credential(
        verificationId: verificationId, smsCode: smsCode));
  }

  Future<void> _link(AuthCredential credential) async {
    final user = _requireUser();
    try {
      await user.linkWithCredential(credential);
    } on FirebaseAuthException catch (error) {
      final inUse = error.code == 'credential-already-in-use' ||
          error.code == 'account-exists-with-different-credential';
      final conflicting = error.credential ?? credential;
      // A phone credential is spent once Firebase checked it; only OAuth
      // identities can be signed in on the side to prove who holds them.
      if (!inUse || conflicting is PhoneAuthCredential) rethrow;
      throw IdentityAlreadyInUse(
        otherIdToken: await _idTokenOnSideApp(conflicting),
        credential: conflicting,
      );
    }
  }

  /// Signs [credential] in on a throwaway Firebase app and returns that
  /// user's ID token, leaving the customer's own session alone.
  Future<String> _idTokenOnSideApp(AuthCredential credential) async {
    const name = 'rapidmart-link';
    final app = Firebase.apps.any((a) => a.name == name)
        ? Firebase.app(name)
        : await Firebase.initializeApp(
            name: name, options: Firebase.app().options);
    final sideAuth = FirebaseAuth.instanceFor(app: app);
    try {
      final result = await sideAuth.signInWithCredential(credential);
      final token = await result.user?.getIdToken(true);
      if (token == null || token.isEmpty) {
        throw FirebaseAuthException(code: 'no-token');
      }
      return token;
    } finally {
      try {
        await sideAuth.signOut();
      } catch (_) {}
    }
  }

  // ------------------------------------------------------------ tokens

  Future<String> getIdToken({bool forceRefresh = false}) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-user',
        message: 'No Firebase user is signed in.',
      );
    }

    final token = await user.getIdToken(forceRefresh);
    if (token == null || token.isEmpty) {
      throw FirebaseAuthException(
        code: 'no-token',
        message: 'Could not fetch Firebase ID token.',
      );
    }

    return token;
  }

  /// Never throws: each half is signed out on its own, so a Google Sign-In
  /// hiccup can't leave Firebase signed in (or the reverse). Signing out of
  /// Google also makes the next "Continue with Google" show the account
  /// chooser instead of silently reusing the last account.
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (_) {}
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
  }

  // ------------------------------------------------------------ helpers

  User _requireUser() {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
          code: 'no-user', message: 'No Firebase user is signed in.');
    }
    return user;
  }

  Future<AuthCredential> _googleCredential() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw FirebaseAuthException(
        code: 'sign_in_cancelled',
        message: 'Google sign-in was cancelled.',
      );
    }

    final googleAuth = await googleUser.authentication;
    return GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
  }

  /// The Apple credential plus the full name Apple shared (first time only).
  Future<(AuthCredential, String?)> _appleCredential() async {
    final rawNonce = _generateNonce();
    final nonce = _sha256ofString(rawNonce);

    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: nonce,
    );

    final oauthCredential = OAuthProvider('apple.com').credential(
      idToken: appleCredential.identityToken,
      rawNonce: rawNonce,
    );

    return (
      oauthCredential,
      appleFullName(appleCredential.givenName, appleCredential.familyName),
    );
  }

  /// "Ayesha" + "Khan" → "Ayesha Khan"; null when Apple shared neither.
  @visibleForTesting
  static String? appleFullName(String? given, String? family) {
    final name = [given, family]
        .map((part) => part?.trim() ?? '')
        .where((part) => part.isNotEmpty)
        .join(' ');
    return name.isEmpty ? null : name;
  }

  String _maskPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return phone;
    return '+* *** *** ${digits.substring(digits.length - 4)}';
  }

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  String _sha256ofString(String input) {
    final bytes = utf8.encode(input);
    return sha256.convert(bytes).toString();
  }
}
