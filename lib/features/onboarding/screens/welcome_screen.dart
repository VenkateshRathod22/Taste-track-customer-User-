import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../controllers/welcome_controller.dart';
import '../widgets/welcome_slide_media.dart';

/// First run: three slides, each a 3D loop (or still) on warm white filling
/// the screen, with the copy and buttons on the empty lower part. The
/// clips fade to white at the bottom, so the page is white and a soft white
/// fade keeps the copy readable whatever the frame.
class WelcomeScreen extends GetView<WelcomeController> {
  const WelcomeScreen({super.key});

  static const _fade = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [
      Color(0xFFFFFFFF),
      Color(0xF2FFFFFF),
      Color(0x00FFFFFF),
    ],
    stops: [0.0, 0.30, 0.50],
  );

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: controller.pageController,
              onPageChanged: controller.onPageChanged,
              itemCount: controller.slides.length,
              itemBuilder: (_, i) => Obx(() => WelcomeSlideMedia(
                    slide: kWelcomeSlides[controller.slides[i]],
                    active: controller.page.value == i,
                  )),
            ),
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: _fade),
              ),
            ),
            Positioned(
              top: top + 8,
              left: 20,
              right: 20,
              child: Obx(() => _SegBar(
                    count: controller.slides.length,
                    active: controller.page.value,
                  )),
            ),
            PositionedDirectional(
              top: top + 22,
              end: 20,
              child: _SkipButton(
                label: context.l10n.commonSkip,
                onPressed: controller.skip,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  0,
                  24,
                  MediaQuery.paddingOf(context).bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() {
                      final index = controller.page.value;
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        transitionBuilder: (child, animation) {
                          final offset = Tween<Offset>(
                            begin: const Offset(0, 0.04),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          ));
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: offset,
                              child: child,
                            ),
                          );
                        },
                        child: _SlideCopy(
                          key: ValueKey(index),
                          icon: kWelcomeSlides[controller.slides[index]].icon,
                          copy: welcomeSlideCopy(
                              context.l10n, controller.slides[index]),
                        ),
                      );
                    }),
                    const SizedBox(height: 22),
                    Obx(() {
                      final last =
                          controller.page.value == controller.slides.length - 1;
                      return Row(
                        children: [
                          Expanded(
                            child: _PrimaryCta(
                              label: last
                                  ? context.l10n.welcomeGetStarted
                                  : context.l10n.commonNext,
                              showArrow: !last,
                              onPressed: controller.next,
                            ),
                          ),
                          // Lets a first-time visitor try Snap to Shop before
                          // signing up; the public visual-search API serves it.
                          if (controller.snapToShop) ...[
                            const SizedBox(width: 10),
                            const _AltCta(
                              icon: PhosphorIconsRegular.camera,
                              onPressed: AppNav.toSnap,
                            ),
                          ],
                        ],
                      );
                    }),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegBar extends StatelessWidget {
  const _SegBar({required this.count, required this.active});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(count, (i) {
        final filled = i <= active;
        return Expanded(
          child: Container(
            height: 3,
            margin: EdgeInsetsDirectional.only(end: i < count - 1 ? 6 : 0),
            decoration: BoxDecoration(
              color: RapidColors.ink.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            clipBehavior: Clip.hardEdge,
            // A fraction of the track, not a width: animating to
            // double.infinity throws (finite ↔ unbounded constraints).
            child: AnimatedFractionallySizedBox(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              alignment: AlignmentDirectional.centerStart,
              widthFactor: filled ? 1 : 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: RapidColors.ink,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const SizedBox(height: 3),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Material(
          color: Colors.white.withValues(alpha: 0.7),
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Text(
                label,
                style: RapidTextStyles.captionBold.copyWith(
                  fontSize: 12.5,
                  color: RapidColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SlideCopy extends StatelessWidget {
  const _SlideCopy({super.key, required this.icon, required this.copy});

  final IconData icon;
  final WelcomeSlideCopy copy;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: RapidColors.primary,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PhosphorIcon(
                icon,
                size: 14,
                color: Colors.white,
              ),
              const SizedBox(width: 7),
              Text(
                copy.chipLabel,
                style: RapidTextStyles.micro
                    .weight(FontWeight.w800)
                    .copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          copy.title,
          style: RapidTextStyles.title.weight(FontWeight.w800).copyWith(
                fontSize: 30,
                letterSpacing: -0.025 * 30,
                height: 1.08,
                color: RapidColors.ink,
              ),
        ),
        const SizedBox(height: 10),
        Text(
          copy.body,
          style: RapidTextStyles.callout.copyWith(
            fontSize: 14.5,
            height: 1.55,
            color: RapidColors.inkMuted,
          ),
        ),
      ],
    );
  }
}

class _PrimaryCta extends StatelessWidget {
  const _PrimaryCta({
    required this.label,
    required this.showArrow,
    required this.onPressed,
  });

  final String label;
  final bool showArrow;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RapidColors.primary,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 17),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: RapidTextStyles.bodyMedium
                    .weight(FontWeight.w800)
                    .copyWith(fontSize: 15.5, color: Colors.white),
              ),
              if (showArrow) ...[
                const SizedBox(width: 8),
                PhosphorIcon(
                  Directionality.of(context) == TextDirection.rtl
                      ? PhosphorIconsBold.arrowLeft
                      : PhosphorIconsBold.arrowRight,
                  size: 18,
                  color: Colors.white,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AltCta extends StatelessWidget {
  const _AltCta({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Material(
          color: Colors.white.withValues(alpha: 0.8),
          child: InkWell(
            onTap: onPressed,
            child: Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: RapidColors.border),
              ),
              child: PhosphorIcon(icon, size: 22, color: RapidColors.ink),
            ),
          ),
        ),
      ),
    );
  }
}
