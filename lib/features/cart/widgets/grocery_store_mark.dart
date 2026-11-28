import 'package:flutter/material.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

/// The official grocery store mark — a bag-of-fresh-produce glyph on a
/// warm gradient badge, standing in for a real store photo/logo wherever
/// the official grocery store needs a compact avatar (cart cards, etc.).
class GroceryStoreMark extends StatelessWidget {
  const GroceryStoreMark({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.32;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(RapidColors.primary, Colors.white, 0.22)!,
            RapidColors.primary,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: RapidColors.primary.withValues(alpha: 0.28),
            blurRadius: size * 0.18,
            offset: Offset(0, size * 0.06),
          ),
        ],
      ),
      child: CustomPaint(painter: _GroceryBagPainter()),
    );
  }
}

class _GroceryBagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;

    // Bag body — rounded trapezoid.
    final bagPoints = [
      Offset(0.27 * s, 0.42 * s),
      Offset(0.73 * s, 0.42 * s),
      Offset(0.65 * s, 0.80 * s),
      Offset(0.35 * s, 0.80 * s),
    ];
    final bagPath = _roundedPolygon(bagPoints, 0.045 * s);
    canvas.drawPath(bagPath, Paint()..color = Colors.white);

    // Handle — single arc over the bag opening.
    final handlePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.052 * s
      ..strokeCap = StrokeCap.round;
    final handlePath = Path()
      ..moveTo(0.40 * s, 0.415 * s)
      ..quadraticBezierTo(0.50 * s, 0.15 * s, 0.60 * s, 0.415 * s);
    canvas.drawPath(handlePath, handlePaint);

    // Fold line hinting the bag opening.
    canvas.drawLine(
      Offset(0.345 * s, 0.475 * s),
      Offset(0.655 * s, 0.475 * s),
      Paint()
        ..color = RapidColors.primary.withValues(alpha: 0.55)
        ..strokeWidth = 0.022 * s
        ..strokeCap = StrokeCap.round,
    );

    // Leaf sprig — a hint of fresh produce peeking out.
    final leafBase = Offset(0.565 * s, 0.395 * s);
    final leafTip = Offset(0.495 * s, 0.215 * s);
    final leafPath = Path()
      ..moveTo(leafBase.dx, leafBase.dy)
      ..quadraticBezierTo(0.415 * s, 0.30 * s, leafTip.dx, leafTip.dy)
      ..quadraticBezierTo(0.615 * s, 0.305 * s, leafBase.dx, leafBase.dy)
      ..close();
    canvas.drawPath(leafPath, Paint()..color = RapidColors.success);
    canvas.drawLine(
      Offset(0.545 * s, 0.375 * s),
      leafTip,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..strokeWidth = 0.014 * s
        ..strokeCap = StrokeCap.round,
    );
  }

  /// Rounds every corner of a convex polygon by [radius], pulling in along
  /// each adjoining edge and joining the cut with a quadratic curve.
  Path _roundedPolygon(List<Offset> points, double radius) {
    final path = Path();
    final n = points.length;

    for (var i = 0; i < n; i++) {
      final curr = points[i];
      final prev = points[(i - 1 + n) % n];
      final next = points[(i + 1) % n];

      final toPrev = prev - curr;
      final toNext = next - curr;
      final start = curr + toPrev * (radius / toPrev.distance);
      final end = curr + toNext * (radius / toNext.distance);

      if (i == 0) {
        path.moveTo(start.dx, start.dy);
      } else {
        path.lineTo(start.dx, start.dy);
      }
      path.quadraticBezierTo(curr.dx, curr.dy, end.dx, end.dy);
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant _GroceryBagPainter oldDelegate) => false;
}
