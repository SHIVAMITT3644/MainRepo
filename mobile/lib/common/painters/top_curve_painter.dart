import 'package:flutter/material.dart';
import '../colors/app_colors.dart';

class TopCurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final peachPaint = Paint()
      ..color = AppColors.softPeach
      ..style = PaintingStyle.fill;

    final pinkPaint = Paint()
      ..color = AppColors.softPink
      ..style = PaintingStyle.fill;

    // Top-left curved shape
    final leftPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.32, 0)
      ..cubicTo(
        size.width * 0.29,
        size.height * 0.11,
        size.width * 0.14,
        size.height * 0.18,
        0,
        size.height * 0.17,
      )
      ..close();

    canvas.drawPath(leftPath, peachPaint);

    // Top-right curved shape
final rightPath = Path()
  ..moveTo(size.width * 0.58, 0)
  ..lineTo(size.width, 0)
  ..lineTo(size.width, size.height * 0.17)
  ..cubicTo(
    size.width * 0.88,
    size.height * 0.14,
    size.width * 0.72,
    size.height * 0.08,
    size.width * 0.68,
    0,
  )
  ..close();

canvas.drawPath(rightPath, pinkPaint);
  }

  @override
  bool shouldRepaint(covariant TopCurvePainter oldDelegate) {
    return false;
  }
}
