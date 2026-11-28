import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../home/widgets/rapid_shimmer.dart';
import 'food_colors.dart';

/// Skeleton matching the Dish customize screen: hero, title/price/description,
/// an option-group list, notes field, and qty stepper.
class DishCustomizeShimmer extends StatelessWidget {
  const DishCustomizeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return RapidShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerBlock(height: 230, radius: 0),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBlock(width: 180, height: 22, radius: 6),
                const SizedBox(height: 10),
                const ShimmerBlock(width: 70, height: 18, radius: 6),
                const SizedBox(height: 12),
                const ShimmerBlock(height: 14, radius: 4),
                const SizedBox(height: 6),
                ShimmerBlock(
                  width: MediaQuery.of(context).size.width * 0.6,
                  height: 14,
                  radius: 4,
                ),
                const SizedBox(height: 26),
                const ShimmerBlock(width: 110, height: 16, radius: 6),
                const SizedBox(height: 16),
                _optionRow(),
                _optionRow(),
                _optionRow(),
                const SizedBox(height: 26),
                const ShimmerBlock(height: 60, radius: 14),
                const SizedBox(height: 18),
                const ShimmerBlock(height: 50, radius: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _optionRow() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          ShimmerBlock(width: 22, height: 22, radius: 11),
          SizedBox(width: 12),
          Expanded(child: ShimmerBlock(height: 14, radius: 4)),
        ],
      ),
    );
  }
}

/// Close (X) button used both while loading and once the dish has loaded,
/// so it's always available even before the hero image renders.
class DishCustomizeCloseButton extends StatelessWidget {
  const DishCustomizeCloseButton({
    super.key,
    required this.onTap,
    this.light = true,
    this.useSafeArea = true,
  });

  final VoidCallback onTap;
  final bool light;

  /// When false (modal sheet), use a fixed inset from the sheet top.
  final bool useSafeArea;

  @override
  Widget build(BuildContext context) {
    final button = GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: light
              ? FoodColors.surface.withValues(alpha: 0.95)
              : FoodColors.field,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: PhosphorIcon(PhosphorIconsBold.x,
              size: 20, color: FoodColors.ink),
        ),
      ),
    );

    if (useSafeArea) {
      return SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child:
              Align(alignment: AlignmentDirectional.centerStart, child: button),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Align(alignment: AlignmentDirectional.centerStart, child: button),
    );
  }
}
