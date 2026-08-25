import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Renders the small decorative botanical leaf vector in the lower right corner.
/// Positioned precisely to ensure it never crosses over headline or text.
class BotanicalLeavesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stemPaint = Paint()
      ..color = const Color(0xFF4C614E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final leafPaint = Paint()
      ..color = const Color(0xFF5E7560)
      ..style = PaintingStyle.fill;

    final leafDarkPaint = Paint()
      ..color = const Color(0xFF455747)
      ..style = PaintingStyle.fill;

    // Anchor stem near the bottom right region (X ~ 75%-92%, Y ~ 55%-88%)
    final stemPath = Path();
    final startPoint = Offset(size.width * 0.92, size.height * 0.88);
    final controlPoint1 = Offset(size.width * 0.85, size.height * 0.72);
    final controlPoint2 = Offset(size.width * 0.68, size.height * 0.65);
    final endPoint = Offset(size.width * 0.60, size.height * 0.52);

    stemPath.moveTo(startPoint.dx, startPoint.dy);
    stemPath.cubicTo(
      controlPoint1.dx, controlPoint1.dy,
      controlPoint2.dx, controlPoint2.dy,
      endPoint.dx, endPoint.dy,
    );

    canvas.drawPath(stemPath, stemPaint);

    // Draw main leaf at the tip
    _drawLeaf(canvas, endPoint, -math.pi * 0.72, 28, 11, leafDarkPaint);

    // Pairs of leaves along the stem
    // Leaf Pair 1 (near top end)
    _drawLeaf(canvas, Offset(size.width * 0.63, size.height * 0.55), -math.pi * 0.45, 26, 10, leafPaint);
    _drawLeaf(canvas, Offset(size.width * 0.63, size.height * 0.55), -math.pi * 0.90, 24, 9, leafDarkPaint);

    // Leaf Pair 2
    _drawLeaf(canvas, Offset(size.width * 0.68, size.height * 0.60), -math.pi * 0.35, 28, 11, leafPaint);
    _drawLeaf(canvas, Offset(size.width * 0.69, size.height * 0.61), -math.pi * 0.85, 26, 10, leafDarkPaint);

    // Leaf Pair 3
    _drawLeaf(canvas, Offset(size.width * 0.74, size.height * 0.66), -math.pi * 0.25, 30, 12, leafPaint);
    _drawLeaf(canvas, Offset(size.width * 0.75, size.height * 0.67), -math.pi * 0.78, 28, 11, leafDarkPaint);

    // Leaf Pair 4
    _drawLeaf(canvas, Offset(size.width * 0.81, size.height * 0.73), -math.pi * 0.20, 32, 13, leafPaint);
    _drawLeaf(canvas, Offset(size.width * 0.82, size.height * 0.74), -math.pi * 0.70, 30, 12, leafDarkPaint);

    // Leaf Pair 5 (near base)
    _drawLeaf(canvas, Offset(size.width * 0.87, size.height * 0.81), -math.pi * 0.15, 30, 12, leafPaint);
    _drawLeaf(canvas, Offset(size.width * 0.88, size.height * 0.82), -math.pi * 0.65, 28, 11, leafDarkPaint);
  }

  void _drawLeaf(
    Canvas canvas,
    Offset position,
    double angle,
    double length,
    double width,
    Paint paint,
  ) {
    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.rotate(angle);

    final path = Path();
    path.moveTo(0, 0);
    path.quadraticBezierTo(length * 0.5, -width * 0.8, length, 0);
    path.quadraticBezierTo(length * 0.5, width * 0.8, 0, 0);
    path.close();

    canvas.drawPath(path, paint);

    // Draw delicate leaf center vein
    final veinPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawLine(const Offset(0, 0), Offset(length * 0.85, 0), veinPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
