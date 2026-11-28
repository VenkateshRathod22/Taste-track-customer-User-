import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

/// Five tappable stars. [onChanged] is null for a read-only display.
class StarRatingInput extends StatelessWidget {
  const StarRatingInput({
    super.key,
    required this.rating,
    this.onChanged,
    this.size = 30,
    this.spacing = 3,
    this.mainAxisAlignment = MainAxisAlignment.center,
  });

  final int rating;
  final ValueChanged<int>? onChanged;
  final double size;
  final double spacing;
  final MainAxisAlignment mainAxisAlignment;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: mainAxisAlignment,
      children: List.generate(5, (index) {
        final filled = index < rating;
        final star = Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing),
          child: PhosphorIcon(
            filled ? PhosphorIconsFill.star : PhosphorIconsRegular.star,
            size: size,
            color: filled ? RapidColors.warning : RapidColors.border,
          ),
        );
        if (onChanged == null) return star;
        return Semantics(
          button: true,
          selected: filled,
          label: '${index + 1}',
          child: GestureDetector(
            key: ValueKey('star-${index + 1}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged!(index + 1),
            child: star,
          ),
        );
      }),
    );
  }
}
