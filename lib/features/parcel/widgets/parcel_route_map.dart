import 'package:flutter/material.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

/// Decorative static route preview — a stylized street grid with a dashed
/// path between a pickup and drop-off pin. Illustrative only; there's no
/// live map/routing integration behind this yet.
class ParcelRouteMap extends StatelessWidget {
  const ParcelRouteMap({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: RapidRadius.brXl,
      child: SizedBox(
        height: 170,
        width: double.infinity,
        child: CustomPaint(
          painter: _RouteMapPainter(),
        ),
      ),
    );
  }
}

class _RouteMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFFEAE6DF));

    final gridPaint = Paint()
      ..color = const Color(0xFFDAD4CB)
      ..strokeWidth = 8;
    for (final y in [size.height * 0.32, size.height * 0.68]) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    for (final x in [size.width * 0.25, size.width * 0.64]) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    final blockPaint = Paint()..color = const Color(0xFFE1DBD2);
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.28, size.height * 0.38, size.width * 0.30,
          size.height * 0.26),
      blockPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.68, size.height * 0.06, size.width * 0.24,
          size.height * 0.22),
      blockPaint,
    );

    final from = Offset(size.width * 0.22, size.height * 0.32);
    final mid = Offset(size.width * 0.25, size.height * 0.68);
    final to = Offset(size.width * 0.78, size.height * 0.68);
    final end = Offset(size.width * 0.78, size.height * 0.78);

    final path = Path()
      ..moveTo(from.dx, from.dy)
      ..lineTo(mid.dx, mid.dy)
      ..lineTo(to.dx, to.dy)
      ..lineTo(end.dx, end.dy);

    final routePaint = Paint()
      ..color = const Color(0xFFE8590C)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    _drawDashedPath(canvas, path, routePaint);

    _drawPin(canvas, from, const Color(0xFF16A34A));
    _drawPin(canvas, end, const Color(0xFFE8590C));
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    const dashLength = 6.0;
    const gapLength = 6.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next.toDouble()), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  void _drawPin(Canvas canvas, Offset center, Color color) {
    canvas.drawCircle(center, 13, Paint()..color = Colors.white);
    canvas.drawCircle(center, 10, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
