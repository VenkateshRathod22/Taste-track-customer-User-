import 'package:flutter/material.dart';

import '../../home/widgets/rapid_shimmer.dart';

class LabTestCatalogShimmer extends StatelessWidget {
  const LabTestCatalogShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return RapidShimmer(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        children: [
          const ShimmerBlock(height: 46, radius: 14),
          const SizedBox(height: 12),
          const ShimmerBlock(height: 64, radius: 16),
          const SizedBox(height: 20),
          const ShimmerBlock(width: 150, height: 18),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(child: ShimmerBlock(height: 150, radius: 18)),
              SizedBox(width: 12),
              Expanded(child: ShimmerBlock(height: 150, radius: 18)),
            ],
          ),
          const SizedBox(height: 24),
          const ShimmerBlock(width: 130, height: 18),
          const SizedBox(height: 12),
          for (var i = 0; i < 4; i++) ...[
            const ShimmerBlock(height: 64, radius: 14),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
