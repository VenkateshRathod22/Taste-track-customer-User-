import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../core/i18n/l10n.dart';
import '../../core/models/auth_user.dart';
import '../../core/notifications/push_permission_prompt.dart';
import 'data/account_deletion_repository.dart';
import 'screens/account_deletion_screen.dart';

/// What happens once a sign-in has routed: a deletion still in its grace
/// period is offered for cancelling, then the notification explainer.
void runAfterSignIn(AuthUser user) {
  SchedulerBinding.instance.addPostFrameCallback((_) async {
    final scheduled = user.deletionScheduledFor;
    if (scheduled != null) await _offerToKeepAccount(scheduled);
    await PushPermissionPrompt.maybeAsk();
  });
}

Future<void> _offerToKeepAccount(DateTime scheduled) async {
  final context = Get.context;
  if (context == null || !context.mounted) return;

  final choice = await RapidDialog.alert(
    context: context,
    title: l10n.accountDeletePromptTitle,
    icon: PhosphorIconsRegular.userMinus,
    body: Text(l10n.accountDeletePromptBody(formatDeletionDate(scheduled)),
        style: RapidTextStyles.body),
    primaryLabel: l10n.accountDeleteKeepButton,
    linkLabel: l10n.accountDeleteContinueButton,
  );
  if (choice != 0) return;

  try {
    await AccountDeletionRepository().cancelDeletion();
    RapidToast.success(l10n.accountDeleteCancelled);
  } catch (_) {
    RapidToast.error(l10n.commonSomethingWentWrong);
  }
}
