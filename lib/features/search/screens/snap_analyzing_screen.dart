import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../controllers/snap_analyzing_controller.dart';

/// Shows the shopper's own photo while the visual search runs, then hands
/// off to search results. Failures stay here with Retry / Retake.
class SnapAnalyzingScreen extends GetView<SnapAnalyzingController> {
  const SnapAnalyzingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bytes = controller.imageBytes;

    return Scaffold(
      // Photo backdrop: kept dark in both themes, like a camera preview.
      backgroundColor: Colors.black,
      body: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (bytes != null)
                  Semantics(
                    image: true,
                    label: context.l10n.snapYourPhoto,
                    child: Image.memory(
                      bytes,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                      errorBuilder: (_, __, ___) => const _PhotoPlaceholder(),
                    ),
                  )
                else
                  const _PhotoPlaceholder(),
                Obx(() => controller.isSearching.value
                    ? const _ScanLine()
                    : const SizedBox.shrink()),
                SafeArea(
                  bottom: false,
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: Padding(
                      padding:
                          const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 0),
                      child: _ScrimButton(
                        icon: PhosphorIconsRegular.x,
                        label: context.l10n.commonClose,
                        onTap: AppNav.back,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 20),
            decoration: BoxDecoration(
              color: RapidColors.surface,
              borderRadius: const BorderRadiusDirectional.only(
                topStart: Radius.circular(RapidRadius.xl),
                topEnd: Radius.circular(RapidRadius.xl),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Obx(() {
                return switch (controller.failure.value) {
                  SnapAnalyzeFailure.none => _ProgressPanel(
                      step: controller.step.value,
                    ),
                  SnapAnalyzeFailure.failed => _FailurePanel(
                      title: context.l10n.snapAnalyzeFailedTitle,
                      body: context.l10n.snapAnalyzeFailedBody,
                      onRetry: controller.retry,
                      onRetake: controller.retake,
                    ),
                  SnapAnalyzeFailure.rateLimited => _FailurePanel(
                      title: context.l10n.snapAnalyzeFailedTitle,
                      body: context.l10n.snapTooManyRequests,
                      onRetry: controller.retry,
                      onRetake: controller.retake,
                    ),
                  SnapAnalyzeFailure.unavailable => _FailurePanel(
                      title: context.l10n.snapUnavailableTitle,
                      body: context.l10n.snapUnavailableBody,
                      onRetake: controller.searchByName,
                      retakeLabel: context.l10n.snapSearchByName,
                    ),
                  SnapAnalyzeFailure.noPhoto => _FailurePanel(
                      title: context.l10n.snapNoPhotoTitle,
                      body: context.l10n.snapNoPhotoBody,
                      onRetake: controller.retake,
                    ),
                };
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressPanel extends StatelessWidget {
  const _ProgressPanel({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final labels = [l.snapStepDetect, l.snapStepAttributes, l.snapStepMatches];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            PhosphorIcon(
              PhosphorIconsFill.sparkle,
              size: 18,
              color: RapidColors.accentStrong,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l.snapAnalyzing,
                style: RapidTextStyles.sectionTitle.copyWith(
                  color: RapidColors.ink,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < SnapAnalyzingController.stepIcons.length; i++)
          _AnalyzingStep(
            icon: SnapAnalyzingController.stepIcons[i],
            label: labels[i],
            done: i < step,
            active: i == step,
          ),
      ],
    );
  }
}

class _FailurePanel extends StatelessWidget {
  const _FailurePanel({
    required this.title,
    required this.body,
    required this.onRetake,
    this.onRetry,
    this.retakeLabel,
  });

  final String title;
  final String body;
  final VoidCallback onRetake;
  final VoidCallback? onRetry;

  /// The second button's label; "Retake" when null.
  final String? retakeLabel;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: RapidColors.dangerSoft,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: PhosphorIcon(
                  PhosphorIconsRegular.warningCircle,
                  size: 18,
                  color: RapidColors.danger,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: RapidTextStyles.sectionTitle.copyWith(
                      color: RapidColors.ink,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    body,
                    style: RapidTextStyles.caption.copyWith(
                      color: RapidColors.inkMuted,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (onRetry != null) ...[
          RapidButton(
            label: l.commonRetry,
            variant: RapidButtonVariant.primary,
            icon: const PhosphorIcon(PhosphorIconsRegular.arrowClockwise,
                size: 18),
            onPressed: onRetry,
          ),
          const SizedBox(height: 10),
        ],
        RapidButton(
          label: retakeLabel ?? l.snapRetake,
          variant: onRetry != null
              ? RapidButtonVariant.ghost
              : RapidButtonVariant.primary,
          icon: const PhosphorIcon(PhosphorIconsRegular.cameraRotate, size: 18),
          onPressed: onRetake,
        ),
      ],
    );
  }
}

class _AnalyzingStep extends StatelessWidget {
  const _AnalyzingStep({
    required this.icon,
    required this.label,
    required this.done,
    required this.active,
  });

  final IconData icon;
  final String label;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final opacity = done || active ? 1.0 : 0.4;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 12),
      child: Opacity(
        opacity: opacity,
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: done
                    ? RapidColors.successSoft
                    : active
                        ? RapidColors.accentSoft
                        : RapidColors.surface2,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: done
                    ? PhosphorIcon(PhosphorIconsBold.check,
                        size: 15, color: RapidColors.success)
                    : active
                        ? const _SpinningIcon()
                        : PhosphorIcon(icon,
                            size: 15, color: RapidColors.inkMuted),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: RapidTextStyles.bodyMedium.copyWith(
                  fontSize: 14,
                  fontWeight:
                      done || active ? FontWeight.w600 : FontWeight.w500,
                  color: RapidColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: PhosphorIcon(
        PhosphorIconsRegular.imageBroken,
        size: 48,
        color: Colors.white.withValues(alpha: 0.6),
      ),
    );
  }
}

/// Close button that stays legible over any photo (dark scrim, light icon).
class _ScrimButton extends StatelessWidget {
  const _ScrimButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.5),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: PhosphorIcon(icon, size: 20, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

/// A soft accent band sweeping over the photo while the search runs.
class _ScanLine extends StatefulWidget {
  const _ScanLine();

  @override
  State<_ScanLine> createState() => _ScanLineState();
}

class _ScanLineState extends State<_ScanLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = RapidColors.accent;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Align(
            alignment: Alignment(0, _controller.value * 1.6 - 0.8),
            child: Container(
              height: 3,
              margin: const EdgeInsetsDirectional.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.55),
                    blurRadius: 16,
                    spreadRadius: 4,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SpinningIcon extends StatefulWidget {
  const _SpinningIcon();

  @override
  State<_SpinningIcon> createState() => _SpinningIconState();
}

class _SpinningIconState extends State<_SpinningIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: PhosphorIcon(
        PhosphorIconsRegular.circleNotch,
        size: 16,
        color: RapidColors.primary,
      ),
    );
  }
}
