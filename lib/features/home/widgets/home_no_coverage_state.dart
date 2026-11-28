import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import 'home_catalog_empty_state.dart';

/// "We don't deliver here yet" hero — shown when the resolved address falls
/// outside every delivery zone. Radar pin animation, an honest no-coverage
/// message, and a change-location action. (There is no waitlist backend, so
/// no sign-up counter or notify-me button.)
class HomeNoCoverageState extends StatefulWidget {
  const HomeNoCoverageState({
    super.key,
    required this.locationLabel,
    required this.onChangeLocation,
  });

  final String locationLabel;
  final VoidCallback onChangeLocation;

  @override
  State<HomeNoCoverageState> createState() => _HomeNoCoverageStateState();
}

class _HomeNoCoverageStateState extends State<HomeNoCoverageState>
    with TickerProviderStateMixin {
  late final AnimationController _ringController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3000))
    ..repeat();
  late final AnimationController _sweepController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3200))
    ..repeat();
  late final AnimationController _blipController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3200))
    ..repeat();

  @override
  void dispose() {
    _ringController.dispose();
    _sweepController.dispose();
    _blipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = homeBrandName();

    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 48, 28, 8),
      child: Column(
        children: [
          _RadarHero(
            ringController: _ringController,
            sweepController: _sweepController,
            blipController: _blipController,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.homeNoCoverageTitle,
            textAlign: TextAlign.center,
            style: RapidTextStyles.heading.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.02 * 24,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              brand.isEmpty
                  ? l10n.homeNoCoverageBody(widget.locationLabel)
                  : l10n.homeNoCoverageBodyBrand(brand, widget.locationLabel),
              textAlign: TextAlign.center,
              style: RapidTextStyles.body.copyWith(
                fontSize: 14.5,
                height: 1.5,
                color: RapidColors.inkMuted,
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 54,
            child: RapidButton(
              label: l10n.homeChangeLocation,
              variant: RapidButtonVariant.primary,
              icon:
                  const PhosphorIcon(PhosphorIconsRegular.mapTrifold, size: 19),
              onPressed: widget.onChangeLocation,
            ),
          ),
        ],
      ),
    );
  }
}

class _RadarHero extends StatelessWidget {
  const _RadarHero({
    required this.ringController,
    required this.sweepController,
    required this.blipController,
  });

  final AnimationController ringController;
  final AnimationController sweepController;
  final AnimationController blipController;

  static const _blipOffsets = [0.4 / 3.2, 1.4 / 3.2, 2.3 / 3.2];
  static const _blipPositions = [
    Offset(58 + 4, 42 + 4),
    Offset(150 + 4, 150 + 4),
    Offset(220 - 46 - 4, 60 + 4),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft radial glow.
          Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  RapidColors.accentSoft,
                  RapidColors.accentSoft.withValues(alpha: 0),
                ],
                stops: const [0, 0.72],
              ),
            ),
          ),
          // Rotating sweep.
          AnimatedBuilder(
            animation: sweepController,
            builder: (context, _) {
              return Transform.rotate(
                angle: sweepController.value * 2 * math.pi,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [
                        RapidColors.primary.withValues(alpha: 0.22),
                        RapidColors.primary.withValues(alpha: 0),
                      ],
                      stops: const [0, 0.55],
                    ),
                  ),
                ),
              );
            },
          ),
          // Pulsing rings.
          for (final offset in [0.0, 1.0 / 3.0, 2.0 / 3.0])
            AnimatedBuilder(
              animation: ringController,
              builder: (context, _) {
                final t = (ringController.value + offset) % 1.0;
                final size = lerpDouble(60, 220, t)!;
                final opacity = (1 - t) * 0.55;
                return Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: RapidColors.primary
                          .withValues(alpha: opacity.clamp(0, 1)),
                      width: 1.5,
                    ),
                  ),
                );
              },
            ),
          // Blips.
          for (var i = 0; i < 3; i++)
            AnimatedBuilder(
              animation: blipController,
              builder: (context, _) {
                final phase =
                    (blipController.value + (1 - _blipOffsets[i])) % 1.0;
                double opacity;
                double scale;
                if (phase < 0.12) {
                  final p = phase / 0.12;
                  opacity = p * 0.5;
                  scale = 0.4 + p * 0.6;
                } else if (phase < 0.40) {
                  opacity = 0.5;
                  scale = 1;
                } else if (phase < 0.80) {
                  final p = (phase - 0.40) / 0.40;
                  opacity = 0.5 * (1 - p);
                  scale = 1 - p * 0.6;
                } else {
                  opacity = 0;
                  scale = 0.4;
                }
                return Positioned(
                  // Decorative radar blips — absolute placement is fine in
                  // either text direction.
                  left: _blipPositions[i].dx - 4,
                  top: _blipPositions[i].dy - 4,
                  child: Opacity(
                    opacity: opacity.clamp(0, 1),
                    child: Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: RapidColors.ink,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          // Center pin.
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: RapidColors.primary,
              boxShadow: [
                BoxShadow(
                  color: RapidColors.primary.withValues(alpha: 0.4),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Center(
              child: PhosphorIcon(
                PhosphorIconsFill.mapPin,
                size: 28,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
