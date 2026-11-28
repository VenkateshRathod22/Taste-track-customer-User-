import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/auth/auth_repository.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/navigation/app_nav.dart';
import '../controllers/account_deletion_controller.dart';
import '../data/account_deletion.dart';
import '../data/account_deletion_repository.dart';
import '../../home/widgets/page_shimmers.dart';
import '../../home/widgets/module_back_bar.dart';
import '../../../core/auth/logout_action.dart';

class AccountDeletionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AccountDeletionController>(
      () => AccountDeletionController(
        AccountDeletionRepository(),
        confirmWord: l10n.accountDeleteConfirmWord,
        onScheduled: (summary) {
          AppNav.offAllNamed(signedOutRoute());
          final date = summary.scheduledFor;
          if (date != null) {
            RapidToast.info(
              l10n.accountDeleteScheduledToast(formatDeletionDate(date)),
              title: l10n.accountDeletePendingTitle,
              duration: const Duration(seconds: 6),
            );
          }
        },
      ),
    );
  }
}

/// "12 Oct 2026" in the app's language.
String formatDeletionDate(DateTime date) =>
    DateFormat.yMMMd(Get.locale?.toLanguageTag()).format(date.toLocal());

/// Profile → Settings → Delete account (App Store 5.1.1(v)).
class AccountDeletionScreen extends GetView<AccountDeletionController> {
  const AccountDeletionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ModuleBackBar(
              title: context.l10n.accountDeleteTitle,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              onBack: () => controller.stage.value == AccountDeletionStage.code
                  ? controller.backToReview()
                  : AppNav.back(),
            ),
            Expanded(child: Obx(() => _body(context))),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    if (controller.isLoading.value) {
      return const DetailShimmer(sections: 2);
    }
    final summary = controller.summary.value;
    if (summary == null) {
      return LoadErrorPage(onRetry: controller.load);
    }
    if (summary.pending) return _pending(context, summary);
    if (controller.stage.value == AccountDeletionStage.code) {
      return _code(context);
    }
    return _review(context, summary);
  }

  Widget _pending(BuildContext context, AccountDeletionSummary summary) {
    final date = summary.scheduledFor;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _Card(
          tone: _Tone.danger,
          icon: PhosphorIconsRegular.clock,
          title: context.l10n.accountDeletePendingTitle,
          children: [
            Text(
              context.l10n.accountDeletePendingBody(
                  date == null ? '—' : formatDeletionDate(date)),
              style: RapidTextStyles.body,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _error(),
        RapidButton(
          label: context.l10n.accountDeleteCancelButton,
          loading: controller.isSubmitting.value,
          onPressed: controller.isSubmitting.value
              ? null
              : () async {
                  await controller.cancelPending();
                  if (controller.errorMessage.value.isEmpty) {
                    RapidToast.success(l10n.accountDeleteCancelled);
                  }
                },
        ),
      ],
    );
  }

  Widget _review(BuildContext context, AccountDeletionSummary summary) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          summary.graceDays > 0
              ? l10n.accountDeleteIntro(summary.graceDays)
              : l10n.accountDeleteIntroNow,
          style: RapidTextStyles.body,
        ),
        const SizedBox(height: 16),
        if (summary.blockers.isNotEmpty) ...[
          _Card(
            tone: _Tone.danger,
            icon: PhosphorIconsRegular.warningCircle,
            title: l10n.accountDeleteBlockedTitle,
            children: [
              for (final blocker in summary.blockers)
                _Bullet(text: blocker.message),
            ],
          ),
          const SizedBox(height: 12),
        ],
        _Card(
          icon: PhosphorIconsRegular.trash,
          title: l10n.accountDeleteWhatGoes,
          children: [for (final line in summary.deletes) _Bullet(text: line)],
        ),
        const SizedBox(height: 12),
        _Card(
          icon: PhosphorIconsRegular.archive,
          title: l10n.accountDeleteWhatStays,
          children: [for (final line in summary.keeps) _Bullet(text: line)],
        ),
        if (summary.canDelete) ...[
          if (summary.wallet != null) ...[
            const SizedBox(height: 12),
            _Card(
              tone: _Tone.warning,
              icon: PhosphorIconsRegular.wallet,
              title: l10n.paymentWallet,
              children: [
                Text(l10n.accountDeleteWalletWarning(summary.wallet!.formatted),
                    style: RapidTextStyles.body),
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: controller.walletConsent.value,
                  onChanged: (value) =>
                      controller.walletConsent.value = value ?? false,
                  title: Text(l10n.accountDeleteWalletConsent,
                      style: RapidTextStyles.bodyMedium),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            onChanged: (value) => controller.reason.value = value,
            maxLength: 500,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: l10n.accountDeleteReasonLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            onChanged: (value) => controller.confirmText.value = value,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            decoration: InputDecoration(
              labelText:
                  l10n.accountDeleteTypeToConfirm(controller.confirmWord),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          _error(),
          RapidButton(
            label: l10n.accountDeleteButton,
            variant: RapidButtonVariant.danger,
            loading: controller.isSubmitting.value,
            onPressed: controller.canSubmit ? controller.submit : null,
          ),
        ],
      ],
    );
  }

  Widget _code(BuildContext context) {
    final phone = Get.find<AuthRepository>().user?.phone ?? '';
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(context.l10n.accountDeleteCodeTitle,
            style: RapidTextStyles.heading.copyWith(fontSize: 18)),
        const SizedBox(height: 8),
        Text(context.l10n.accountDeleteCodeBody(phone),
            style: RapidTextStyles.body),
        const SizedBox(height: 20),
        RapidOtpInput(
          onChanged: (code) => controller.otpCode.value = code,
          onCompleted: (_) => controller.confirmCode(),
        ),
        const SizedBox(height: 20),
        _error(),
        RapidButton(
          label: context.l10n.accountDeleteCodeButton,
          variant: RapidButtonVariant.danger,
          loading: controller.isSubmitting.value,
          onPressed: controller.otpCode.value.length == 6 &&
                  !controller.isSubmitting.value
              ? controller.confirmCode
              : null,
        ),
      ],
    );
  }

  Widget _error() {
    final message = controller.errorMessage.value;
    if (message.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(message,
          style: RapidTextStyles.body.copyWith(color: RapidColors.danger)),
    );
  }
}

enum _Tone { neutral, warning, danger }

class _Card extends StatelessWidget {
  const _Card({
    required this.icon,
    required this.title,
    required this.children,
    this.tone = _Tone.neutral,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;
  final _Tone tone;

  @override
  Widget build(BuildContext context) {
    final accent = switch (tone) {
      _Tone.danger => RapidColors.danger,
      _Tone.warning => RapidColors.warning,
      _Tone.neutral => RapidColors.ink,
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tone == _Tone.neutral
            ? RapidColors.surface
            : accent.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: tone == _Tone.neutral
                ? RapidColors.border
                : accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PhosphorIcon(icon, size: 18, color: accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title,
                    style: RapidTextStyles.bodyMedium
                        .copyWith(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('•  ', style: RapidTextStyles.body),
          Expanded(child: Text(text, style: RapidTextStyles.body)),
        ],
      ),
    );
  }
}
