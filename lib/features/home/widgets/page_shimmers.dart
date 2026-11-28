import 'package:flutter/material.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import 'rapid_shimmer.dart';

/// Shape of the leading thumbnail in a [ListShimmer] row.
enum ShimmerLeading { none, circle, square }

/// First-load skeleton for list pages (orders, tickets, parcels, messages,
/// notifications, addresses…): rows of an optional thumbnail, two or three
/// text lines and an optional trailing pill, as bordered cards or as plain
/// rows split by hairlines.
class ListShimmer extends StatelessWidget {
  const ListShimmer({
    super.key,
    this.leading = ShimmerLeading.square,
    this.leadingSize = 44,
    this.lines = 2,
    this.trailing = false,
    this.cards = true,
    this.footer = false,
    this.itemCount = 6,
    this.padding = const EdgeInsets.all(16),
    this.shrinkWrap = false,
  });

  final ShimmerLeading leading;
  final double leadingSize;
  final int lines;

  /// A status pill at the end of the first line.
  final bool trailing;

  /// Bordered cards with gaps; false gives flat rows with dividers.
  final bool cards;

  /// A full-width bar under the text (a card's action or progress row).
  final bool footer;
  final int itemCount;
  final EdgeInsetsGeometry padding;

  /// Inside another scroll view (a section of a page, a sliver).
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return RapidShimmer(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: shrinkWrap,
        padding: padding,
        itemCount: itemCount,
        separatorBuilder: (_, __) => cards
            ? const SizedBox(height: 12)
            : Divider(height: 1, color: RapidColors.border),
        itemBuilder: (_, i) {
          final row = _Row(
            index: i,
            leading: leading,
            leadingSize: leadingSize,
            lines: lines,
            trailing: trailing,
            footer: footer,
          );
          if (!cards) {
            return Padding(
                padding: const EdgeInsets.symmetric(vertical: 14), child: row);
          }
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: RapidRadius.brLg,
              border: Border.all(color: RapidColors.border),
            ),
            child: row,
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.index,
    required this.leading,
    required this.leadingSize,
    required this.lines,
    required this.trailing,
    required this.footer,
  });

  final int index;
  final ShimmerLeading leading;
  final double leadingSize;
  final int lines;
  final bool trailing;
  final bool footer;

  @override
  Widget build(BuildContext context) {
    // Vary the line lengths a little so the list doesn't read as a grid.
    const widths = [0.6, 0.85, 0.45];
    final odd = index.isOdd;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (leading != ShimmerLeading.none) ...[
              ShimmerBlock(
                width: leadingSize,
                height: leadingSize,
                radius: leading == ShimmerLeading.circle ? 999 : 12,
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var l = 0; l < lines; l++) ...[
                    if (l > 0) SizedBox(height: l == 1 ? 8 : 7),
                    FractionallySizedBox(
                      widthFactor: (widths[l % widths.length] - (odd ? 0.1 : 0))
                          .clamp(0.3, 1.0),
                      child: ShimmerBlock(height: l == 0 ? 14 : 11, radius: 6),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing) ...[
              const SizedBox(width: 12),
              const ShimmerBlock(width: 64, height: 22, radius: 999),
            ],
          ],
        ),
        if (footer) ...[
          const SizedBox(height: 14),
          const ShimmerBlock(height: 40, radius: 12),
        ],
      ],
    );
  }
}

/// First-load skeleton for detail pages (a ticket, a parcel, a booking, a
/// promotion…): a summary card, then a few sections of label/value rows.
class DetailShimmer extends StatelessWidget {
  const DetailShimmer({
    super.key,
    this.hero = false,
    this.sections = 3,
    this.padding = const EdgeInsets.all(16),
  });

  /// A tall image / map block first.
  final bool hero;
  final int sections;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return RapidShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hero) ...[
              const ShimmerBlock(height: 200, radius: 20),
              const SizedBox(height: 16),
            ],
            const _ShimmerCard(
              children: [
                FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 0.55,
                  child: ShimmerBlock(height: 18, radius: 6),
                ),
                SizedBox(height: 10),
                FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 0.8,
                  child: ShimmerBlock(height: 12, radius: 6),
                ),
                SizedBox(height: 14),
                ShimmerBlock(width: 96, height: 24, radius: 999),
              ],
            ),
            for (var s = 0; s < sections; s++) ...[
              const SizedBox(height: 14),
              _ShimmerCard(
                children: [
                  const FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: 0.35,
                    child: ShimmerBlock(height: 15, radius: 6),
                  ),
                  for (var r = 0; r < (s.isEven ? 3 : 2); r++) ...[
                    const SizedBox(height: 14),
                    const _ValueRow(),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Order tracking: map, the status timeline, items, then the bill.
class OrderTrackingShimmer extends StatelessWidget {
  const OrderTrackingShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return RapidShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ShimmerBlock(height: 220, radius: 20),
            const SizedBox(height: 16),
            _ShimmerCard(
              children: [
                const FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 0.4,
                  child: ShimmerBlock(height: 17, radius: 6),
                ),
                for (var i = 0; i < 5; i++) ...[
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const ShimmerBlock(width: 20, height: 20, radius: 999),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: i.isEven ? 0.55 : 0.7,
                          child: const ShimmerBlock(height: 13, radius: 6),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
            const _ShimmerCard(
              children: [
                FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 0.3,
                  child: ShimmerBlock(height: 17, radius: 6),
                ),
                SizedBox(height: 16),
                _ValueRow(),
                SizedBox(height: 12),
                _ValueRow(),
              ],
            ),
            const SizedBox(height: 14),
            const _ShimmerCard(
              children: [
                _ValueRow(),
                SizedBox(height: 12),
                _ValueRow(),
                SizedBox(height: 12),
                _ValueRow(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Chat thread: alternating incoming and outgoing bubbles.
class ChatShimmer extends StatelessWidget {
  const ChatShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    const bubbles = [
      (false, 0.62, 44.0),
      (true, 0.5, 40.0),
      (false, 0.72, 62.0),
      (true, 0.42, 40.0),
      (true, 0.6, 52.0),
      (false, 0.5, 40.0),
    ];
    return RapidShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          for (final (mine, width, height) in bubbles)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Align(
                alignment: mine
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  widthFactor: width,
                  child: ShimmerBlock(height: height, radius: 16),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// "Label ........ value".
class _ValueRow extends StatelessWidget {
  const _ValueRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 0.45,
            child: ShimmerBlock(height: 12, radius: 6),
          ),
        ),
        SizedBox(width: 12),
        ShimmerBlock(width: 64, height: 12, radius: 6),
      ],
    );
  }
}
