import 'package:circle_flags/circle_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/auth/auth_gate.dart';
import '../../../core/auth/firebase_auth_service.dart';
import '../../../core/config/app_config_controller.dart';
import '../../../core/config/legal_links.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/widgets/brand_logo.dart';
import '../controllers/auth_controller.dart';
import '../../../core/routes/app_routes.dart';

class AuthScreen extends GetView<AuthController> {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Opened by a gate (guest mode): it can be closed, back to browsing.
    final gate = AuthGate.active;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && gate) AuthGate.cancel();
      },
      child: Scaffold(
        backgroundColor: RapidColors.surface,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                child: Obx(
                  () => Row(
                    children: [
                      if (controller.stage.value == 'otp')
                        RapidIconButton(
                          subtle: true,
                          icon: PhosphorIcon(context.backArrow),
                          onTap: controller.backToPhone,
                        )
                      else if (gate)
                        Semantics(
                          label: context.l10n.commonClose,
                          button: true,
                          child: const RapidIconButton(
                            subtle: true,
                            icon: PhosphorIcon(PhosphorIconsBold.x),
                            onTap: AppNav.back,
                          ),
                        )
                      else ...[
                        // Reached after a logout or an expired session:
                        // nothing to go back to, so offer browsing as a
                        // guest instead of signing in.
                        const Spacer(),
                        TextButton(
                          onPressed: () =>
                              AppNav.offAllNamed(AppRoutes.locationSetup),
                          child: Text(context.l10n.commonSkip,
                              style: RapidTextStyles.captionBold.copyWith(
                                  fontSize: 13.5, color: RapidColors.inkMuted)),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: ListView(
                    children: [
                      // Only when the operator uploaded a logo; nothing
                      // otherwise, so the default layout is unchanged.
                      const BrandLogo(
                        height: 36,
                        fallback: SizedBox.shrink(),
                        alignment: AlignmentDirectional.centerStart,
                        padding: EdgeInsetsDirectional.only(bottom: 20),
                      ),
                      Obx(
                        () => Text(
                          controller.stage.value == 'phone'
                              ? context.l10n.authWelcome
                              : context.l10n.authVerifyNumber,
                          style: RapidTextStyles.title,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Obx(
                        () => Text(
                          controller.stage.value == 'phone'
                              ? context.l10n.authPhonePrompt
                              : context.l10n.authOtpPrompt(
                                  controller.phoneMasked.value.isEmpty
                                      ? context.l10n.authOtpPromptFallbackTarget
                                      : controller.phoneMasked.value,
                                ),
                          style: RapidTextStyles.body
                              .copyWith(color: RapidColors.inkMuted),
                        ),
                      ),
                      Obx(() {
                        final error = controller.errorMessage.value;
                        final info = controller.infoMessage.value;
                        if (error.isEmpty && info.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            error.isNotEmpty ? error : info,
                            style: RapidTextStyles.caption.copyWith(
                                color: error.isNotEmpty
                                    ? RapidColors.danger
                                    : RapidColors.success),
                          ),
                        );
                      }),
                      const SizedBox(height: 26),
                      Obx(
                        () => controller.stage.value == 'phone'
                            ? _buildPhoneStage(context)
                            : _buildOtpStage(context),
                      ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => LegalLinks.showSheet(context),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Text(
                    context.l10n
                        .authTermsApp(AppConfigController.currentSiteTitle),
                    textAlign: TextAlign.center,
                    style: RapidTextStyles.micro.copyWith(
                      color: RapidColors.inkMuted,
                      decoration: TextDecoration.underline,
                      decorationColor: RapidColors.inkMuted,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneStage(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Obx(
              () {
                final country = controller.selectedCountry.value;
                return Material(
                  color: const Color.fromRGBO(6, 4, 4, 0),
                  child: InkWell(
                    onTap: () => controller.pickCountry(context),
                    borderRadius: RapidRadius.brSm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 13),
                      decoration: BoxDecoration(
                        border: Border.all(color: RapidColors.border),
                        borderRadius: RapidRadius.brSm,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleFlag(
                            country.countryCode.toLowerCase(),
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          PhosphorIcon(
                            PhosphorIconsRegular.caretDown,
                            size: 14,
                            color: RapidColors.inkMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '+${country.phoneCode}',
                            style: RapidTextStyles.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Obx(
                () => TextField(
                  controller: controller.phone,
                  keyboardType: TextInputType.phone,
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(15),
                  ],
                  style: RapidTextStyles.body,
                  decoration: InputDecoration(
                    hintText: controller.phoneHint,
                    border: const OutlineInputBorder(
                        borderRadius: RapidRadius.brSm),
                  ),
                  onChanged: (_) => controller.errorMessage.value = '',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Obx(
          () => RapidButton(
            label: controller.isLoading.value
                ? context.l10n.authPleaseWait
                : context.l10n.commonContinue,
            onPressed:
                controller.isLoading.value ? null : controller.continueToOtp,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(context.l10n.authOrContinueWith,
                  style: RapidTextStyles.caption),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 10),
        Obx(
          () => _socialButton(
            const RapidBrandLogo.google(size: 19),
            context.l10n.authContinueWithGoogle,
            controller.isLoading.value ? null : controller.signInWithGoogle,
          ),
        ),
        // Sign in with Apple has no native sheet on Android.
        if (FirebaseAuthService.appleSignInAvailable) ...[
          const SizedBox(height: 10),
          Obx(
            () => _socialButton(
              const RapidBrandLogo.apple(size: 20),
              context.l10n.authContinueWithApple,
              controller.isLoading.value ? null : controller.signInWithApple,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildOtpStage(BuildContext context) {
    return Column(
      children: [
        Obx(
          () => RapidOtpInput(
            key: ValueKey(controller.otpInputVersion.value),
            autofocus: false,
            onChanged: controller.setOtpCode,
            onCompleted: (_) => controller.verifyOtp(),
          ),
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (controller.resendSeconds.value > 0) {
            return Text(
              context.l10n.authResendIn(controller.resendCountdownLabel),
              style:
                  RapidTextStyles.caption.copyWith(color: RapidColors.inkMuted),
            );
          }
          return TextButton(
            onPressed:
                controller.isLoading.value ? null : controller.resendCode,
            child: Text(
              context.l10n.authResendCode,
              style: RapidTextStyles.captionBold
                  .copyWith(color: RapidColors.accentStrong),
            ),
          );
        }),
        const SizedBox(height: 16),
        Obx(
          () => RapidButton(
            label: controller.isLoading.value
                ? context.l10n.authVerifying
                : context.l10n.authVerifyAndContinue,
            onPressed: controller.isLoading.value ? null : controller.verifyOtp,
          ),
        ),
      ],
    );
  }

  /// [onTap] null while a sign-in is already running, so a second tap can't
  /// start a competing one.
  Widget _socialButton(Widget logo, String label, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        opacity: onTap == null ? 0.5 : 1,
        duration: const Duration(milliseconds: 150),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            border: Border.all(color: RapidColors.border, width: 1.5),
            borderRadius: RapidRadius.brMd,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              logo,
              const SizedBox(width: 10),
              Text(label, style: RapidTextStyles.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
