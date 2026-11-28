import 'package:flutter/material.dart';

import '../../home/widgets/rapid_shimmer.dart';

class DoctorListShimmer extends StatelessWidget {
  const DoctorListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return RapidShimmer(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        children: [
          const ShimmerBlock(height: 88, radius: 20),
          const SizedBox(height: 18),
          Row(
            children: List.generate(
              4,
              (i) => const Padding(
                padding: EdgeInsetsDirectional.only(end: 8),
                child: ShimmerBlock(width: 78, height: 34, radius: 999),
              ),
            ),
          ),
          const SizedBox(height: 18),
          for (var i = 0; i < 3; i++) ...[
            const ShimmerBlock(height: 110, radius: 20),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
