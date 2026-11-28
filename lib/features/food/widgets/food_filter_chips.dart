import 'package:flutter/material.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import 'food_colors.dart';

/// Horizontal pill chips — selected = ink fill + white text (not orange).
class FoodFilterChips extends StatelessWidget {
  const FoodFilterChips({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.padding = const EdgeInsetsDirectional.fromSTEB(18, 2, 18, 0),
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: labels.length,
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (context, i) {
          final on = i == selectedIndex;
          return GestureDetector(
            onTap: () => onSelected(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? FoodColors.ink : FoodColors.field,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                labels[i],
                style: RapidTextStyles.captionBold.copyWith(
                  fontSize: 13,
                  height: 1.0,
                  fontWeight: FontWeight.w700,
                  color: on ? FoodColors.surface : FoodColors.ink,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
