import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../controllers/snap_capture_controller.dart';

/// Snap to Shop entry: take a photo with the system camera or pick one
/// from the gallery. No fake viewfinder — the photo the shopper picks is
/// what gets analyzed and shown back to them.
class SnapCaptureScreen extends GetView<SnapCaptureController> {
  const SnapCaptureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;

    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 0),
              child: Row(
                children: [
                  _CircleButton(
                    icon: PhosphorIconsRegular.x,
                    tooltip: l.commonClose,
                    onTap: AppNav.back,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Row(
                      children: [
                        PhosphorIcon(
                          PhosphorIconsFill.sparkle,
                          size: 16,
                          color: RapidColors.accentStrong,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            l.snapTitle,
                            overflow: TextOverflow.ellipsis,
                            style: RapidTextStyles.subhead.copyWith(
                              color: RapidColors.ink,
                              fontSize: 17,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 180,
                      decoration: BoxDecoration(
                        color: RapidColors.accentSoft,
                        borderRadius: RapidRadius.brXl,
                      ),
                      child: Center(
                        child: Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: RapidColors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: RapidColors.border),
                          ),
                          child: Center(
                            child: PhosphorIcon(
                              PhosphorIconsFill.camera,
                              size: 36,
                              color: RapidColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      l.snapCaptureHeadline,
                      style: RapidTextStyles.heading.copyWith(
                        color: RapidColors.ink,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.snapCaptureBody,
                      style: RapidTextStyles.body.copyWith(
                        color: RapidColors.inkMuted,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _Tip(
                      icon: PhosphorIconsRegular.sun,
                      label: l.snapTipCenter,
                    ),
                    _Tip(
                      icon: PhosphorIconsRegular.package,
                      label: l.snapTipOneItem,
                    ),
                    _Tip(
                      icon: PhosphorIconsRegular.square,
                      label: l.snapTipBackground,
                    ),
                    Obx(() {
                      final message = controller.error.value;
                      if (message.isEmpty) return const SizedBox.shrink();
                      return _ErrorBanner(
                        message: message,
                        onDismiss: controller.clearError,
                        dismissLabel: l.commonClose,
                      );
                    }),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 20),
              child: Obx(() {
                final busy = controller.isCapturing.value;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RapidButton(
                      label: l.snapTakePhoto,
                      variant: RapidButtonVariant.primary,
                      icon: const PhosphorIcon(PhosphorIconsFill.camera,
                          size: 18),
                      loading: busy,
                      onPressed: busy ? null : controller.captureFromCamera,
                    ),
                    const SizedBox(height: 10),
                    RapidButton(
                      label: l.snapChooseFromGallery,
                      variant: RapidButtonVariant.ghost,
                      icon: const PhosphorIcon(PhosphorIconsRegular.image,
                          size: 18),
                      onPressed: busy ? null : controller.pickFromGallery,
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: RapidColors.surface2,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: PhosphorIcon(icon, size: 18, color: RapidColors.ink),
          ),
        ),
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: RapidColors.surface2,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: PhosphorIcon(icon, size: 16, color: RapidColors.primary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: RapidTextStyles.bodyMedium.copyWith(
                color: RapidColors.ink,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({
    required this.message,
    required this.onDismiss,
    required this.dismissLabel,
  });

  final String message;
  final VoidCallback onDismiss;
  final String dismissLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsetsDirectional.only(top: 8),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 8, 12),
      decoration: BoxDecoration(
        color: RapidColors.dangerSoft,
        borderRadius: RapidRadius.brMd,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PhosphorIcon(
            PhosphorIconsRegular.warningCircle,
            size: 18,
            color: RapidColors.danger,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: RapidTextStyles.caption.copyWith(
                color: RapidColors.ink,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
          Semantics(
            button: true,
            label: dismissLabel,
            child: GestureDetector(
              onTap: onDismiss,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: PhosphorIcon(
                  PhosphorIconsRegular.x,
                  size: 16,
                  color: RapidColors.inkMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
