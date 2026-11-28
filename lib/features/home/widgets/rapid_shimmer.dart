import 'package:flutter/material.dart';

/// Lightweight shimmer sweep — no third-party package.
class RapidShimmer extends StatefulWidget {
  const RapidShimmer({super.key, required this.child});

  final Widget child;

  @override
  State<RapidShimmer> createState() => _RapidShimmerState();
}

class _RapidShimmerState extends State<RapidShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            final t = _controller.value;
            final dark = Theme.of(context).brightness == Brightness.dark;
            return LinearGradient(
              begin: Alignment(-1.4 + 2.8 * t, 0),
              end: Alignment(-0.4 + 2.8 * t, 0),
              colors: dark
                  ? const [
                      Color(0xFF2A2D31),
                      Color(0xFF3A3E43),
                      Color(0xFF2A2D31),
                    ]
                  : const [
                      Color(0xFFE8EAED),
                      Color(0xFFF5F6F7),
                      Color(0xFFE8EAED),
                    ],
              stops: const [0.25, 0.5, 0.75],
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Rounded placeholder block used inside [RapidShimmer].
class ShimmerBlock extends StatelessWidget {
  const ShimmerBlock({
    super.key,
    this.width,
    this.height,
    this.radius = 12,
  });

  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF2A2D31)
            : const Color(0xFFE8EAED),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
