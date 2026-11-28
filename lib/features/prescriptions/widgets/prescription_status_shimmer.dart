import 'package:flutter/material.dart';

import '../../home/widgets/rapid_shimmer.dart';

class PrescriptionStatusShimmer extends StatelessWidget {
  const PrescriptionStatusShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return RapidShimmer(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ShimmerBlock(height: 90, radius: 20),
            const SizedBox(height: 20),
            const ShimmerBlock(width: 140, height: 18),
            const SizedBox(height: 14),
            for (var i = 0; i < 4; i++) ...[
              const Row(
                children: [
                  ShimmerBlock(width: 28, height: 28, radius: 14),
                  SizedBox(width: 12),
                  Expanded(child: ShimmerBlock(height: 40)),
                ],
              ),
              const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    );
  }
}
