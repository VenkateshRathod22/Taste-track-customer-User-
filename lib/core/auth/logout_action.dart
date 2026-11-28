import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../i18n/l10n.dart';
import '../navigation/app_nav.dart';
import '../realtime/realtime_service.dart';
import '../routes/app_routes.dart';
import '../../features/engagement/data/favourites_controller.dart';
import '../../features/engagement/data/pending_link_store.dart';
import '../../features/screens/data/screen_services.dart';
import 'auth_repository.dart';

/// Shared logout handler for every entry point that offers it.
///
/// Confirms first — logging out clears the session and drops any in-progress
/// cart or order state, so it shouldn't happen on a stray tap.
Future<void> confirmAndLogout(BuildContext context) async {
  final confirmed = await RapidDialog.confirmDestructive(
    context: context,
    title: context.l10n.logoutConfirmTitle,
    icon: PhosphorIconsRegular.signOut,
    confirmLabel: context.l10n.settingsLogOut,
    body: Text(
      context.l10n.logoutConfirmBody,
      style: RapidTextStyles.body,
    ),
  );

  if (confirmed != true) return;

  await signOutLocally();

  // offAll so back-navigation can't land on an authenticated screen.
  AppNav.offAllNamed(signedOutRoute());
}

/// Where a signed-out customer lands: sign-in, once they've seen the intro
/// (it never replays after a logout); the intro only on a first run.
String signedOutRoute() => Get.find<AuthRepository>().onboardingComplete
    ? AppRoutes.auth
    : AppRoutes.welcome;

/// Everything a sign-out does except the confirmation and the navigation —
/// also used after an account deletion is requested. Never throws: a dead
/// socket or cache must not leave the customer half signed in.
Future<void> signOutLocally() async {
  // Drop the socket before the token goes: its channels were authorised for
  // this user, and the next one must not inherit them.
  try {
    if (Get.isRegistered<RealtimeService>()) {
      await Get.find<RealtimeService>().disconnect();
    }
  } catch (_) {}

  // Revokes the server token, signs out of Firebase, and clears local session.
  await Get.find<AuthRepository>().logout();

  // Cached screens can hold this customer's "Order again" rail.
  try {
    await ScreenServices.maybe?.repository.cache.clear();
  } catch (_) {}

  // Saved items belong to this customer (docs/ENGAGEMENT.md).
  FavouritesController.maybe?.clear();

  // A link held for sign-in must not open for the next account.
  try {
    await PendingLinkStore.maybe?.clear();
  } catch (_) {}
}

/// Runs after a global 401 has already cleared the session (see
/// [AuthRepository.handleUnauthorized]): close the socket, return to sign-in
/// and say why, instead of leaving the customer on a screen that can only
/// fail.
Future<void> handleSessionExpired() async {
  if (Get.isRegistered<RealtimeService>()) {
    await Get.find<RealtimeService>().disconnect();
  }
  await ScreenServices.maybe?.repository.cache.clear();
  FavouritesController.maybe?.clear();
  const signedOutRoutes = {
    AppRoutes.splash,
    AppRoutes.welcome,
    AppRoutes.auth,
  };
  if (signedOutRoutes.contains(Get.currentRoute)) return;

  AppNav.offAllNamed(signedOutRoute());
  RapidToast.info(l10n.common2SessionExpired);
}
