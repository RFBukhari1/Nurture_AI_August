import 'package:flutter/material.dart';

/// Renders the soft sage organic blob on the left and the pink flowing
/// organic wave stretching across the bottom width of the screen.
class OrganicBlobsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 1. Soft Sage Organic Blob (Bottom Left)
    final sagePaint = Paint()
      ..color = const Color(0xFFC4D4BF).withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final sagePath = Path();
    // Start at bottom left
    sagePath.moveTo(0, size.height * 0.62);
    // Smooth bezier curves creating an organic blob shape on the left
    sagePath.cubicTo(
      size.width * 0.18, size.height * 0.60,
      size.width * 0.38, size.height * 0.66,
      size.width * 0.32, size.height * 0.78,
    );
    sagePath.cubicTo(
      size.width * 0.28, size.height * 0.86,
      size.width * 0.15, size.height * 0.92,
      0, size.height * 0.90,
    );
    sagePath.close();

    canvas.drawPath(sagePath, sagePaint);

    // 2. Secondary Soft Sage Accent / Layering
    final sageAccentPaint = Paint()
      ..color = const Color(0xFFB5C7AE).withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    final sageAccentPath = Path();
    sageAccentPath.moveTo(0, size.height * 0.68);
    sageAccentPath.cubicTo(
      size.width * 0.12, size.height * 0.65,
      size.width * 0.26, size.height * 0.72,
      size.width * 0.22, size.height * 0.82,
    );
    sageAccentPath.cubicTo(
      size.width * 0.18, size.height * 0.88,
      size.width * 0.08, size.height * 0.92,
      0, size.height * 0.95,
    );
    sageAccentPath.close();

    canvas.drawPath(sageAccentPath, sageAccentPaint);

    // 3. Pink Flowing Organic Wave (Stretching across the entire bottom width)
    final pinkPaint = Paint()
      ..color = const Color(0xFFECC2C5).withValues(alpha: 0.9)
      ..style = PaintingStyle.fill;

    final pinkPath = Path();
    // Start from left bottom edge
    pinkPath.moveTo(0, size.height * 0.80);
    // Flowing organic wave rising slightly in middle-left and sweeping down to bottom right
    pinkPath.cubicTo(
      size.width * 0.15, size.height * 0.73,
      size.width * 0.35, size.height * 0.70,
      size.width * 0.55, size.height * 0.77,
    );
    pinkPath.cubicTo(
      size.width * 0.75, size.height * 0.84,
      size.width * 0.90, size.height * 0.80,
      size.width, size.height * 0.82,
    );
    // Connect to bottom right corner and across the bottom
    pinkPath.lineTo(size.width, size.height);
    pinkPath.lineTo(0, size.height);
    pinkPath.close();

    canvas.drawPath(pinkPath, pinkPaint);

    // 4. Secondary Pink Layering Wave for watercolor depth
    final pinkLayerPaint = Paint()
      ..color = const Color(0xFFE5AFA6).withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;

    final pinkLayerPath = Path();
    pinkLayerPath.moveTo(size.width * 0.30, size.height);
    pinkLayerPath.cubicTo(
      size.width * 0.45, size.height * 0.83,
      size.width * 0.70, size.height * 0.76,
      size.width, size.height * 0.85,
    );
    pinkLayerPath.lineTo(size.width, size.height);
    pinkLayerPath.close();

    canvas.drawPath(pinkLayerPath, pinkLayerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
