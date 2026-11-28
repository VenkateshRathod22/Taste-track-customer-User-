import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../home/widgets/rapid_shimmer.dart';

/// Skeleton matching seller storefront: cover, logo, info, CTAs, tabs, grid.
class SellerStorefrontShimmer extends StatelessWidget {
  const SellerStorefrontShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: Stack(
        children: [
          RapidShimmer(
            child: CustomScrollView(
              physics: const NeverScrollableScrollPhysics(),
              slivers: [
                const SliverToBoxAdapter(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ShimmerBlock(height: 200, radius: 0),
                      PositionedDirectional(
                        start: 16,
                        bottom: -28,
                        child: ShimmerBlock(width: 72, height: 72, radius: 36),
                      ),
                    ],
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 40, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Expanded(
                                child: ShimmerBlock(height: 22, radius: 6)),
                            SizedBox(width: 12),
                            ShimmerBlock(width: 110, height: 28, radius: 999),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const ShimmerBlock(width: 200, height: 14, radius: 4),
                        const SizedBox(height: 8),
                        const ShimmerBlock(width: 260, height: 14, radius: 4),
                        const SizedBox(height: 16),
                        const Row(
                          children: [
                            Expanded(
                                child: ShimmerBlock(height: 44, radius: 12)),
                            SizedBox(width: 10),
                            Expanded(
                                child: ShimmerBlock(height: 44, radius: 12)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const ShimmerBlock(height: 72, radius: 14),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 36,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: 4,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 10),
                            itemBuilder: (_, __) => const ShimmerBlock(
                              width: 72,
                              height: 28,
                              radius: 8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Row(
                          children: [
                            Expanded(child: _ProductCardSkeleton()),
                            SizedBox(width: 12),
                            Expanded(child: _ProductCardSkeleton()),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Row(
                          children: [
                            Expanded(child: _ProductCardSkeleton()),
                            SizedBox(width: 12),
                            Expanded(child: _ProductCardSkeleton()),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          PositionedDirectional(
            top: top + 8,
            start: 12,
            child: Material(
              color: RapidColors.surface.withValues(alpha: 0.92),
              shape: const CircleBorder(),
              child: IconButton(
                onPressed: AppNav.back,
                tooltip: context.l10n.commonBack,
                icon: PhosphorIcon(context.backArrow, color: RapidColors.ink),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductCardSkeleton extends StatelessWidget {
  const _ProductCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: ShimmerBlock(radius: 14),
        ),
        SizedBox(height: 8),
        ShimmerBlock(height: 12, radius: 4),
        SizedBox(height: 6),
        ShimmerBlock(width: 64, height: 14, radius: 4),
      ],
    );
  }
}
