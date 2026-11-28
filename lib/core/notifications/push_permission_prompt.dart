import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../i18n/l10n.dart';
import 'notification_service.dart';

/// Asks for notification permission once the customer is signed in, behind
/// a short explainer, instead of an unexplained OS prompt on first launch.
/// Does nothing when the OS already has an answer or push is off in
/// Settings.
class PushPermissionPrompt {
  const PushPermissionPrompt._();

  static bool _shownThisRun = false;

  static Future<void> maybeAsk() async {
    if (_shownThisRun || !Get.isRegistered<NotificationService>()) return;
    final push = Get.find<NotificationService>();
    await push.ready.timeout(const Duration(seconds: 5), onTimeout: () {});
    if (!push.pushEnabled || !await push.permissionUndecided) return;

    final context = Get.context;
    if (context == null || !context.mounted) return;
    _shownThisRun = true;

    final choice = await RapidDialog.alert(
      context: context,
      title: l10n.pushPrimerTitle,
      icon: PhosphorIconsRegular.bellRinging,
      body: Text(l10n.pushPrimerBody, style: RapidTextStyles.body),
      primaryLabel: l10n.pushPrimerAllow,
      linkLabel: l10n.pushPrimerLater,
    );
    if (choice != 0) return;

    if (await push.requestPermission()) await push.registerCurrentToken();
  }
}
