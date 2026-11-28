import 'package:flutter/material.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import 'food_colors.dart';

/// Primary CTA — 56px tall, radius 16, optional count pill + trailing amount.
class FoodPrimaryCta extends StatelessWidget {
  const FoodPrimaryCta({
    super.key,
    required this.label,
    required this.onPressed,
    this.amount,
    this.count,
    this.enabled = true,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? amount;
  final int? count;
  final bool enabled;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final active = enabled && !loading && onPressed != null;

    return GestureDetector(
      onTap: active ? onPressed : null,
      child: Opacity(
        opacity: active ? 1 : 0.5,
        child: Container(
          height: 56,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: FoodColors.primary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: loading
              ? const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  ),
                )
              : Row(
                  children: [
                    if (count != null && count! > 0) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$count',
                          style: RapidTextStyles.captionBold.copyWith(
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Text(
                        label,
                        style: RapidTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (amount != null)
                      Text(
                        amount!,
                        style: RapidTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
