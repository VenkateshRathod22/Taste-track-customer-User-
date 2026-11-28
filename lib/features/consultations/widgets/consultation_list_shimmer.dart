import 'package:flutter/material.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../home/widgets/rapid_shimmer.dart';

/// First load of My consultations: cards shaped like `_ConsultationCard` —
/// doctor, patient · fee · date, status pill and an action button.
class ConsultationListShimmer extends StatelessWidget {
  const ConsultationListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return RapidShimmer(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) => Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: RapidRadius.brLg,
            border: Border.all(color: RapidColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FractionallySizedBox(
                          widthFactor: index.isEven ? 0.55 : 0.45,
                          child: const ShimmerBlock(height: 15, radius: 6),
                        ),
                        const SizedBox(height: 8),
                        FractionallySizedBox(
                          widthFactor: index.isEven ? 0.8 : 0.7,
                          child: const ShimmerBlock(height: 11, radius: 6),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const ShimmerBlock(width: 72, height: 24, radius: 999),
                ],
              ),
              // Every other card carries an action, as real lists do.
              if (index.isEven) ...[
                const SizedBox(height: 14),
                const ShimmerBlock(height: 44, radius: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
