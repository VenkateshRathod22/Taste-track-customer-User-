import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/auth/auth_gate.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../controllers/account_setup_controller.dart';

class AccountSetupScreen extends GetView<AccountSetupController> {
  const AccountSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // A new account named from a gate: leaving still counts as signed in.
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && AuthGate.active) AuthGate.cancel();
      },
      child: Scaffold(
        backgroundColor: RapidColors.surface,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: RapidIconButton(
                    subtle: true,
                    icon: PhosphorIcon(context.backArrow),
                    onTap: AppNav.back,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  children: [
                    Text(
                        controller.isEdit
                            ? context.l10n.profileEditTitle
                            : context.l10n.accountSetupTitle,
                        style: RapidTextStyles.title),
                    const SizedBox(height: 8),
                    Text(
                      controller.isEdit
                          ? context.l10n.profileEditSubtitle
                          : context.l10n.accountSetupSubtitle,
                      style: RapidTextStyles.body
                          .copyWith(color: RapidColors.inkMuted),
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: GestureDetector(
                        onTap: controller.pickPhoto,
                        child: Obx(() {
                          final url = controller.avatarUrl.value;
                          final hasPhoto = url != null && url.isNotEmpty;
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 84,
                                height: 84,
                                decoration: BoxDecoration(
                                  color: RapidColors.accentSoft,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: RapidColors.border),
                                  image: hasPhoto
                                      ? DecorationImage(
                                          image: NetworkImage(url),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: controller.isUploadingPhoto.value
                                    ? const Center(
                                        child: SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2.5),
                                        ),
                                      )
                                    : hasPhoto
                                        ? null
                                        : PhosphorIcon(
                                            PhosphorIconsRegular.user,
                                            size: 40,
                                            color: RapidColors.ink,
                                          ),
                              ),
                              PositionedDirectional(
                                end: -2,
                                bottom: -2,
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: RapidColors.accent,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: RapidColors.surface, width: 2),
                                  ),
                                  child: PhosphorIcon(
                                    PhosphorIconsFill.camera,
                                    size: 15,
                                    color: RapidColors.onAccent,
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _field(context.l10n.accountSetupFullName,
                        TextField(controller: controller.name)),
                    const SizedBox(height: 14),
                    _field(
                      context.l10n.accountSetupEmail,
                      TextField(
                        controller: controller.email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: context.l10n.onbEmailHint,
                          prefixIcon: const PhosphorIcon(
                            PhosphorIconsRegular.envelopeSimple,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                    if (controller.showReferral) ...[
                      const SizedBox(height: 14),
                      _field(
                        context.l10n.engReferralFieldLabel,
                        Obx(() => TextField(
                              controller: controller.referralCode,
                              textCapitalization: TextCapitalization.characters,
                              decoration: InputDecoration(
                                hintText: context.l10n.engReferralCodeHint,
                                errorText:
                                    controller.referralError.value.isEmpty
                                        ? null
                                        : controller.referralError.value,
                                errorMaxLines: 3,
                                prefixIcon: const PhosphorIcon(
                                  PhosphorIconsRegular.gift,
                                  size: 18,
                                ),
                              ),
                            )),
                      ),
                    ],
                    Obx(() {
                      final error = controller.errorMessage.value;
                      if (error.isEmpty) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          error,
                          style: RapidTextStyles.caption
                              .copyWith(color: RapidColors.danger),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Obx(
                  () => RapidButton(
                    label: controller.isLoading.value
                        ? context.l10n.commonSaving
                        : controller.isEdit
                            ? context.l10n.commonSave
                            : context.l10n.commonContinue,
                    onPressed:
                        controller.isLoading.value ? null : controller.submit,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: RapidTextStyles.captionBold
                .copyWith(color: RapidColors.inkMuted)),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}
