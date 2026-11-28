import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../home/widgets/rapid_shimmer.dart';
import 'food_colors.dart';

/// Skeleton matching the Restaurant screen: hero, overlapping info card,
/// filter chips, and a menu list of image + text rows.
class RestaurantShimmer extends StatelessWidget {
  const RestaurantShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    // Taller than short screens: cut off at the bottom like the page it
    // stands in for, instead of overflowing.
    return RapidShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ShimmerBlock(height: 230, radius: 0),
            Transform.translate(
              offset: const Offset(0, -26),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: FoodColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: FoodColors.border),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBlock(width: 160, height: 22, radius: 6),
                      SizedBox(height: 8),
                      ShimmerBlock(width: 90, height: 14, radius: 4),
                      SizedBox(height: 18),
                      ShimmerBlock(height: 36, radius: 8),
                    ],
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: Row(
                children: [
                  ShimmerBlock(width: 84, height: 34, radius: 999),
                  SizedBox(width: 10),
                  ShimmerBlock(width: 74, height: 34, radius: 999),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: List.generate(4, (_) => const _MenuItemRow()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItemRow extends StatelessWidget {
  const _MenuItemRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBlock(width: 140, height: 16, radius: 5),
                const SizedBox(height: 8),
                const ShimmerBlock(width: 60, height: 14, radius: 4),
                const SizedBox(height: 8),
                ShimmerBlock(
                    width: MediaQuery.of(context).size.width * 0.35,
                    height: 12,
                    radius: 4),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const ShimmerBlock(width: 96, height: 96, radius: 14),
        ],
      ),
    );
  }
}

/// Round icon button used in the loading skeleton so navigation stays
/// available even before the restaurant data has loaded.
class RestaurantCloseButton extends StatelessWidget {
  const RestaurantCloseButton(
      {super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: FoodColors.surface.withValues(alpha: 0.95),
                shape: BoxShape.circle,
              ),
              child: Center(
                  child: PhosphorIcon(icon, size: 20, color: FoodColors.ink)),
            ),
          ),
        ),
      ),
    );
  }
}
