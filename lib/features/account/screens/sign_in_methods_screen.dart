import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../controllers/sign_in_methods_controller.dart';
import '../../home/widgets/module_back_bar.dart';

class SignInMethodsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SignInMethodsController>(() => SignInMethodsController());
  }
}

class SignInMethodsScreen extends GetView<SignInMethodsController> {
  const SignInMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: Obx(
          () => ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
            children: [
              ModuleBackBar(
                  title: l10n.signInMethodsTitle, padding: EdgeInsets.zero),
              const SizedBox(height: 12),
              Text(l10n.signInMethodsIntro, style: RapidTextStyles.body),
              const SizedBox(height: 16),
              _MethodRow(
                logo: PhosphorIcon(PhosphorIconsFill.phone,
                    size: 18, color: RapidColors.ink),
                label: l10n.signInMethodPhone,
                linked: controller.has('phone'),
                busy: false,
                onAdd: null,
                child: controller.has('phone') ? null : _phoneLink(context),
              ),
              _MethodRow(
                logo: const RapidBrandLogo.google(size: 18),
                label: l10n.signInMethodGoogle,
                linked: controller.has('google.com'),
                busy: controller.busy.value == 'google.com',
                onAdd: controller.linkGoogle,
              ),
              if (controller.appleAvailable)
                _MethodRow(
                  logo: const RapidBrandLogo.apple(size: 19),
                  label: l10n.signInMethodApple,
                  linked: controller.has('apple.com'),
                  busy: controller.busy.value == 'apple.com',
                  onAdd: controller.linkApple,
                ),
              if (controller.errorMessage.value.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(controller.errorMessage.value,
                      style: RapidTextStyles.body
                          .copyWith(color: RapidColors.danger)),
                ),
              if (controller.infoMessage.value.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(controller.infoMessage.value,
                      style: RapidTextStyles.body
                          .copyWith(color: RapidColors.success)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _phoneLink(BuildContext context) {
    final l10n = context.l10n;
    final waitingForCode = controller.phoneSession.value != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!waitingForCode) ...[
          TextField(
            keyboardType: TextInputType.phone,
            onChanged: (value) => controller.phoneInput.value = value,
            style: RapidTextStyles.body.copyWith(fontSize: 14),
            decoration: InputDecoration(
              hintText: l10n.signInMethodPhoneHint,
              hintStyle: RapidTextStyles.body
                  .copyWith(fontSize: 14, color: RapidColors.inkMuted),
              filled: true,
              fillColor: RapidColors.surface2,
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: RapidColors.primary),
              ),
            ),
          ),
          const SizedBox(height: 10),
          RapidButton(
            label: l10n.signInMethodSendCode,
            variant: RapidButtonVariant.primary,
            loading: controller.busy.value == 'phone',
            onPressed:
                controller.busy.value.isEmpty ? controller.sendPhoneCode : null,
          ),
        ] else ...[
          Text(
              l10n.accountDeleteCodeBody(
                  controller.phoneSession.value!.phoneMasked),
              style: RapidTextStyles.body),
          const SizedBox(height: 12),
          RapidOtpInput(
            onChanged: (code) => controller.otpCode.value = code,
            onCompleted: (_) => controller.confirmPhoneCode(),
          ),
          const SizedBox(height: 8),
          RapidButton(
            label: l10n.signInMethodVerify,
            variant: RapidButtonVariant.primary,
            loading: controller.busy.value == 'phone',
            onPressed: controller.otpCode.value.length == 6 &&
                    controller.busy.value.isEmpty
                ? controller.confirmPhoneCode
                : null,
          ),
        ],
      ],
    );
  }
}

/// One sign-in method: logo tile, name, and its state — a green "Linked"
/// chip, an "Add" pill, or a spinner while linking. [child] (the phone
/// form) sits inside the same card, under the row.
class _MethodRow extends StatelessWidget {
  const _MethodRow({
    required this.logo,
    required this.label,
    required this.linked,
    required this.busy,
    required this.onAdd,
    this.child,
  });

  final Widget logo;
  final String label;
  final bool linked;
  final bool busy;
  final VoidCallback? onAdd;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final child = this.child;
    final Widget? trailing;
    if (linked) {
      trailing = Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: RapidColors.successSoft,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(PhosphorIconsBold.check,
                size: 12, color: RapidColors.success),
            const SizedBox(width: 4),
            Text(l10n.signInMethodLinked,
                style: RapidTextStyles.captionBold
                    .copyWith(fontSize: 12, color: RapidColors.success)),
          ],
        ),
      );
    } else if (busy) {
      trailing = const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2));
    } else if (onAdd != null) {
      trailing = Semantics(
        button: true,
        label: '${l10n.signInMethodAdd} $label',
        child: GestureDetector(
          onTap: onAdd,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: RapidColors.accentSoft,
              borderRadius: BorderRadius.circular(999),
            ),
            child: ExcludeSemantics(
              child: Text(l10n.signInMethodAdd,
                  style: RapidTextStyles.captionBold
                      .copyWith(fontSize: 13, color: RapidColors.accentStrong)),
            ),
          ),
        ),
      );
    } else {
      trailing = null;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 36,
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: RapidColors.surface2,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(child: logo),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(label,
                      style: RapidTextStyles.bodyMedium
                          .weight(FontWeight.w600)
                          .copyWith(fontSize: 14)),
                ),
                if (trailing != null) trailing,
              ],
            ),
          ),
          if (child != null) ...[
            const SizedBox(height: 12),
            child,
          ],
        ],
      ),
    );
  }
}
