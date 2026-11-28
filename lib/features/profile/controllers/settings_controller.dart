import 'package:flutter/material.dart';
import 'package:app_settings/app_settings.dart';
import 'package:get/get.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/auth/auth_repository.dart';
import '../../../core/auth/session_store.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/notifications/notification_service.dart';

/// Device preferences. All three persist in [SessionStore] so they survive
/// leaving the screen, restarts and logout.
class SettingsController extends GetxController with WidgetsBindingObserver {
  late final RxBool push;

  /// Notifications are switched off for the app in the system settings —
  /// the switch then shows off, with a way to the system page.
  final osBlocked = false.obs;
  late final RxBool promo;
  late final RxBool dark;

  /// Guards the push toggle while its token call is in flight.
  final pushBusy = false.obs;

  SessionStore get _session => Get.find<SessionStore>();

  @override
  void onInit() {
    super.onInit();
    push = _session.pushEnabled.obs;
    // The server keeps the Promotions choice (marketing pushes are sent from
    // there); the local value is only the signed-out / offline fallback.
    promo = (_session.user?.marketingPushOptIn ?? _session.promoEnabled).obs;
    dark = _session.darkModeEnabled.obs;
    WidgetsBinding.instance.addObserver(this);
    refreshOsPermission();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  /// Back from the system settings: re-read the permission.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refreshOsPermission();
  }

  Future<void> refreshOsPermission() async {
    if (!Get.isRegistered<NotificationService>()) return;
    final blocked = await Get.find<NotificationService>().permissionDenied;
    if (!isClosed) osBlocked.value = blocked;
  }

  /// The app's notification page in the system settings.
  Future<void> openSystemSettings() async {
    try {
      await AppSettings.openAppSettings(type: AppSettingsType.notification);
    } catch (_) {}
  }

  /// Off unregisters this device's FCM token so the server stops sending;
  /// on registers it again.
  Future<void> setPush(bool value) async {
    if (pushBusy.value) return;
    push.value = value;
    pushBusy.value = true;
    try {
      if (Get.isRegistered<NotificationService>()) {
        await Get.find<NotificationService>().setPushEnabled(value);
      } else {
        await _session.setPushEnabled(value);
      }
    } finally {
      pushBusy.value = false;
    }
  }

  /// Saved to the backend (`marketing_push_opt_in`); rolls back with a
  /// message when the save fails.
  final promoBusy = false.obs;

  Future<void> setPromo(bool value) async {
    if (promoBusy.value) return;
    final previous = promo.value;
    promo.value = value;
    promoBusy.value = true;
    try {
      if (Get.isRegistered<AuthRepository>() &&
          Get.find<AuthRepository>().isLoggedIn) {
        await Get.find<AuthRepository>()
            .updateProfile(marketingPushOptIn: value);
      }
      await _session.setPromoEnabled(value);
    } catch (_) {
      promo.value = previous;
      RapidToast.error(l10n.engPromoSaveFailed);
    } finally {
      promoBusy.value = false;
    }
  }

  Future<void> setDarkMode(bool value) async {
    dark.value = value;
    final mode = value ? Brightness.dark : Brightness.light;
    RapidBrand.setBrightness(mode);
    await _session.setDarkModeEnabled(value);
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
    Get.forceAppUpdate();
  }
}
