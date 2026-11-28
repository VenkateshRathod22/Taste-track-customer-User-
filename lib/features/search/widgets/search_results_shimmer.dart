import 'package:flutter/material.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../home/widgets/rapid_shimmer.dart';

/// Skeleton for the search results grid, shown while a query is in flight.
///
/// [classic] matches the marketplace card (rating + review line); the default
/// matches the leaner delivery card used for the official grocery store.
class SearchResultsShimmer extends StatelessWidget {
  const SearchResultsShimmer({
    super.key,
    this.classic = false,
    this.itemCount = 6,
    this.shrinkWrap = false,
  });

  final bool classic;
  final int itemCount;

  /// Inside another scroll view (a sliver, a page section).
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 16 padding each side + 12 gutter between two columns.
        final cellWidth = (constraints.maxWidth - 32 - 12) / 2;

        return RapidShimmer(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: shrinkWrap,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: classic ? 16 : 12,
              // Same cells as the results they stand in for.
              mainAxisExtent: RapidProductGrid.cellExtent(context, cellWidth),
            ),
            itemCount: itemCount,
            itemBuilder: (_, __) => _CellSkeleton(
              imageSize: cellWidth,
              classic: classic,
            ),
          ),
        );
      },
    );
  }
}

class _CellSkeleton extends StatelessWidget {
  const _CellSkeleton({required this.imageSize, required this.classic});

  final double imageSize;
  final bool classic;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerBlock(width: imageSize, height: imageSize, radius: 16),
        const SizedBox(height: 10),
        const ShimmerBlock(height: 13, radius: 4),
        const SizedBox(height: 6),
        const ShimmerBlock(width: 80, height: 13, radius: 4),
        const SizedBox(height: 10),
        const ShimmerBlock(width: 56, height: 15, radius: 4),
        if (classic) ...[
          const SizedBox(height: 10),
          const ShimmerBlock(width: 92, height: 12, radius: 4),
        ],
      ],
    );
  }
}
