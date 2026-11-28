import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/auth/auth_repository.dart';
import '../../../core/auth/session_store.dart';
import '../../../core/config/app_config_controller.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/network/api_client.dart';
import '../../../core/routes/app_routes.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../screens/host/app_screen_navigator.dart';
import '../../screens/host/screen_action_router.dart';
import 'app_links.dart';
import 'pending_link_store.dart';
import 'referral_repository.dart';

/// Glue between DeepLinkService and the app (docs/ENGAGEMENT.md §Links):
/// parses links against the bootstrap's share origin / scheme and opens them
/// through the same ScreenActionRouter the Screen Builder uses.
///
/// Content links need a signed-in customer inside the shell: one opened while
/// signed out, or during account / onboarding location setup, is held in
/// [PendingLinkStore] and opened when the customer lands in the shell
/// ([openPending], called by MainShell). Invite codes are kept by
/// ReferralRepository for account setup.
abstract final class EngagementLinkOpener {
  static Object? parse(Uri uri) {
    final links = Get.isRegistered<AppConfigController>()
        ? Get.find<AppConfigController>().bootstrap?.links
        : null;
    final base = links?.baseUrl;
    final host = base == null ? null : Uri.tryParse(base)?.host;
    return AppLinkParser.parse(
      uri,
      scheme: links?.scheme ?? 'rapidmart',
      allowedHosts: {if (host != null && host.isNotEmpty) host},
    );
  }

  static ScreenActionRouter router({ScreenNavigator? navigator}) {
    return ScreenActionRouter(
      navigator: navigator ?? const AppScreenNavigator(),
      screenKey: 'deeplink',
      officialGrocerySlug: CartController.officialGrocerySlug,
    );
  }

  static bool get _signedIn =>
      Get.isRegistered<AuthRepository>() &&
      Get.find<AuthRepository>().isLoggedIn;

  static void open(Object target) {
    switch (target) {
      case ReferralLinkTarget(:final code):
        ReferralRepository.maybe?.savePendingCode(code);
        if (_signedIn && Get.currentRoute != AppRoutes.accountSetup) {
          AppNav.toNamed(AppRoutes.walletReferral, arguments: code);
        }
      case ActionLinkTarget(:final action):
        if (_holdNow) {
          debugPrint(
              'deep link held until sign-in: ${action.type.name}/${action.ref}');
          PendingLinkStore.maybe?.hold(target);
          return;
        }
        router().route(action);
      case OrderNumberLinkTarget(:final number):
        if (_holdNow) {
          PendingLinkStore.maybe?.hold(target);
          return;
        }
        _openOrder(number);
    }
  }

  static bool get _holdNow => shouldHold(
        signedIn: _signedIn,
        route: Get.currentRoute,
        arguments: Get.arguments,
      );

  /// Whether a content link must wait for the shell: signed out, or still on
  /// a launch / sign-in / account setup / onboarding address screen. (The
  /// same screens opened from inside the app — editing the profile, the
  /// address picker — don't hold it.)
  static bool shouldHold({
    required bool signedIn,
    required String route,
    Object? arguments,
  }) {
    if (!signedIn) return true;
    return switch (route) {
      '' ||
      '/' ||
      AppRoutes.splash ||
      AppRoutes.welcome ||
      AppRoutes.auth =>
        true,
      AppRoutes.accountSetup =>
        !(arguments is Map && arguments['edit'] == true),
      AppRoutes.locationSetup => arguments != true,
      _ => false,
    };
  }

  /// Opens the link held while the customer signed in (if still fresh).
  /// Order links open only for the order's owner: the lookup is scoped to
  /// the signed-in customer.
  static void openPending() {
    final store = PendingLinkStore.maybe;
    if (store == null || !_signedIn) return;
    final target = store.take();
    if (target != null) open(target);
  }

  static Future<void> _openOrder(String number) async {
    try {
      final api = ApiClient()..setToken(Get.find<SessionStore>().accessToken);
      final response = await api
          .get('/api/orders/lookup/${Uri.encodeComponent(number)}', auth: true);
      final data = response['data'];
      final id = data is Map ? data['id'] : null;
      if (id != null) AppNav.toOrderTracking('$id');
    } catch (error) {
      debugPrint('order link $number not opened: $error');
    }
  }
}
