import 'package:flutter/material.dart';

/// Status dot that breathes an expanding ring while an order is moving —
/// the design's `@keyframes pulse` on the live status.
class PulsingStatusDot extends StatefulWidget {
  const PulsingStatusDot({
    super.key,
    required this.color,
    this.pulsing = true,
    this.size = 7,
  });

  final Color color;
  final bool pulsing;
  final double size;

  @override
  State<PulsingStatusDot> createState() => _PulsingStatusDotState();
}

class _PulsingStatusDotState extends State<PulsingStatusDot>
    with SingleTickerProviderStateMixin {
  // Created up front, not lazily: a dot that never pulsed would otherwise
  // build its controller inside dispose(), when ticker lookups are unsafe.
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    if (widget.pulsing) _controller.repeat();
  }

  @override
  void didUpdateWidget(PulsingStatusDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pulsing == oldWidget.pulsing) return;

    if (widget.pulsing) {
      _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
    );

    if (!widget.pulsing) {
      return SizedBox(width: widget.size, height: widget.size, child: dot);
    }

    // The ring grows to 6px beyond the dot and fades out, so the row's height
    // never changes — the halo is painted inside a fixed box.
    final boxSize = widget.size + 12;

    return SizedBox(
      width: boxSize,
      height: boxSize,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = Curves.easeOut.transform(_controller.value.clamp(0.0, 1.0));
          final spread = 6.0 * (t / 0.7).clamp(0.0, 1.0);
          final opacity = t >= 0.7 ? 0.0 : 0.5 * (1 - t / 0.7);

          return Center(
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withValues(alpha: opacity),
                    spreadRadius: spread,
                  ),
                ],
              ),
              child: child,
            ),
          );
        },
        child: dot,
      ),
    );
  }
}

/// Progress track that eases to its new width when an order advances, rather
/// than jumping — the design's `transition: width .4s`.
class OrderProgressBar extends StatelessWidget {
  const OrderProgressBar({
    super.key,
    required this.value,
    required this.color,
    required this.trackColor,
  });

  final double value;
  final Color color;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: Container(
        height: 5,
        color: trackColor,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          builder: (context, fraction, __) => FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: fraction,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
