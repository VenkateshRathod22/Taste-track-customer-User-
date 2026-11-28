import 'package:flutter/material.dart';

import '../../home/widgets/rapid_shimmer.dart';

/// Skeleton matching the grocery PDP: hero image well, stock badge, title,
/// description, and the "Frequently bought together" rail.
class GroceryProductDetailShimmer extends StatelessWidget {
  const GroceryProductDetailShimmer({super.key, this.heroHeight = 300});

  final double heroHeight;

  @override
  Widget build(BuildContext context) {
    return RapidShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBlock(height: heroHeight, radius: 0),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBlock(width: 96, height: 24, radius: 999),
                const SizedBox(height: 14),
                const ShimmerBlock(height: 22, radius: 6),
                const SizedBox(height: 8),
                ShimmerBlock(
                  width: MediaQuery.sizeOf(context).width * 0.45,
                  height: 22,
                  radius: 6,
                ),
                const SizedBox(height: 18),
                const ShimmerBlock(height: 14, radius: 4),
                const SizedBox(height: 8),
                ShimmerBlock(
                  width: MediaQuery.sizeOf(context).width * 0.7,
                  height: 14,
                  radius: 4,
                ),
                const SizedBox(height: 30),
                const ShimmerBlock(width: 210, height: 18, radius: 6),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < 4; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  const _CardSkeleton(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Matches [GroceryProductCard] at width 128: square image tile, two title
/// lines, price.
class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 128,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBlock(width: 128, height: 128, radius: 16),
          SizedBox(height: 10),
          ShimmerBlock(height: 13, radius: 4),
          SizedBox(height: 6),
          ShimmerBlock(width: 80, height: 13, radius: 4),
          SizedBox(height: 10),
          ShimmerBlock(width: 56, height: 15, radius: 4),
        ],
      ),
    );
  }
}

/// Bottom bar skeleton — price block on the left, action button on the right.
class GroceryProductDetailBottomBarShimmer extends StatelessWidget {
  const GroceryProductDetailBottomBarShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const RapidShimmer(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBlock(width: 84, height: 22, radius: 999),
                  SizedBox(height: 8),
                  ShimmerBlock(width: 96, height: 16, radius: 4),
                ],
              ),
            ),
            SizedBox(width: 12),
            ShimmerBlock(width: 160, height: 48, radius: 999),
          ],
        ),
      ),
    );
  }
}
