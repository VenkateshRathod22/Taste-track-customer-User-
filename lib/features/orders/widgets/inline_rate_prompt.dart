import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';

/// "What would you rate it? ☆☆☆☆☆" on a delivered order. A tap opens the
/// rating screen with that many stars already chosen (a rating is one
/// submission — store, rider, items and a comment together).
class InlineRatePrompt extends StatelessWidget {
  const InlineRatePrompt({
    super.key,
    required this.onRate,
    this.label,
    this.starSize = 28,
    this.vertical = false,
  });

  final ValueChanged<int> onRate;

  /// Defaults to "What would you rate it?".
  final String? label;
  final double starSize;

  /// Label above centred stars (the delivered-order hero) instead of beside.
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Text(
      label ?? l10n.ordersRatePrompt,
      style: vertical
          ? RapidTextStyles.heading.copyWith(fontSize: 22)
          : RapidTextStyles.bodyMedium,
      textAlign: vertical ? TextAlign.center : TextAlign.start,
    );
    final stars = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Semantics(
            button: true,
            label: l10n.ordersRateStars(i),
            child: InkResponse(
              onTap: () => onRate(i),
              radius: starSize * 0.8,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: starSize * 0.08),
                child: PhosphorIcon(
                  PhosphorIconsRegular.star,
                  size: starSize,
                  color: RapidColors.inkMuted.withValues(alpha: 0.7),
                ),
              ),
            ),
          ),
      ],
    );
    if (vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [text, const SizedBox(height: 14), stars],
      );
    }
    return Row(
      children: [
        Expanded(child: text),
        const SizedBox(width: 8),
        stars,
      ],
    );
  }
}
