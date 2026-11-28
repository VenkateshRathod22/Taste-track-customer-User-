import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

import '../../../core/auth/auth_repository.dart';
import '../../../core/config/app_config_controller.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/notifications/push_permission_prompt.dart';
import '../../../core/routes/app_routes.dart';
import '../../engagement/data/favourites_controller.dart';
import '../../screens/data/screen_deep_link.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _bootstrap();
  }

  /// Long enough for the logo not to flash; the real wait is [_ready].
  static const _minimumShown = Duration(milliseconds: 300);

  /// A first launch has no cached market yet: wait (briefly) for the
  /// bootstrap so the first screen already prices in the right currency
  /// and language. Later launches hydrate from the cache instantly.
  static const _bootstrapWait = Duration(seconds: 4);

  Future<void> _ready() async {
    if (!Get.isRegistered<AppConfigController>()) return;
    final config = Get.find<AppConfigController>();
    if (config.isLoaded) return;
    try {
      await config.bootstrapRx.stream
          .firstWhere((b) => b != null)
          .timeout(_bootstrapWait);
    } catch (_) {
      // Offline or slow: carry on with the fallback market.
    }
  }

  Future<void> _bootstrap() async {
    await Future.wait([Future<void>.delayed(_minimumShown), _ready()]);
    if (isClosed) return;

    final auth = Get.find<AuthRepository>();
    var route = AppRoutes.welcome;

    if (auth.isLoggedIn) {
      try {
        final user = await auth.refreshUser();
        // Hearts everywhere read the saved ids (docs/ENGAGEMENT.md).
        FavouritesController.maybe?.refresh();
        route =
            user.hasDefaultAddress ? AppRoutes.main : AppRoutes.locationSetup;
      } on ApiException catch (error) {
        if (error.statusCode == 401 || error.statusCode == 403) {
          await auth.clearStaleSession();
          route = auth.onboardingComplete ? AppRoutes.auth : AppRoutes.welcome;
        } else {
          route =
              auth.requiresLocation ? AppRoutes.locationSetup : AppRoutes.main;
        }
      } catch (_) {
        route =
            auth.requiresLocation ? AppRoutes.locationSetup : AppRoutes.main;
      }
    } else if (auth.canBrowseAsGuest) {
      // Guest mode: browse where they picked; sign-in comes at checkout.
      route = AppRoutes.main;
    } else if (auth.onboardingComplete) {
      route = AppRoutes.locationSetup;
    }

    if (isClosed) return;

    // Push starts after runApp; give it a moment to read the message that
    // cold-started the app before deciding where to land.
    if (route == AppRoutes.main && Get.isRegistered<NotificationService>()) {
      await Get.find<NotificationService>()
          .ready
          .timeout(const Duration(seconds: 2), onTimeout: () {});
      if (isClosed) return;
    }

    // A notification that cold-started the app: land on Home first so Back
    // from the order goes somewhere sensible, then open it on top. Anywhere
    // else (location setup) it stays pending until the shell is up
    // (PendingLinkLauncher).
    final pending =
        route == AppRoutes.main && Get.isRegistered<NotificationService>()
            ? Get.find<NotificationService>().takePendingLaunch()
            : null;

    if (route == AppRoutes.main) {
      SchedulerBinding.instance
          .addPostFrameCallback((_) => PushPermissionPrompt.maybeAsk());
    }

    // Signed out (welcome / sign-in): a stale cold-start push must not open
    // later on top of whoever signs in next.
    if (route != AppRoutes.main &&
        route != AppRoutes.locationSetup &&
        Get.isRegistered<NotificationService>()) {
      Get.find<NotificationService>().takePendingLaunch();
    }

    if (pending == null) {
      AppNav.offNamed(route);
      _releaseDeepLinks();
      return;
    }

    AppNav.offAllNamed(AppRoutes.main);
    SchedulerBinding.instance.addPostFrameCallback(
        (_) => Get.find<NotificationService>().openLaunch(pending));
    _releaseDeepLinks();
  }

  /// A rapidmart:// link that launched the app opens on top of wherever the
  /// splash just went (it would have been replaced if opened earlier).
  void _releaseDeepLinks() {
    if (Get.isRegistered<DeepLinkService>()) {
      Get.find<DeepLinkService>().markReady();
    }
  }
}
