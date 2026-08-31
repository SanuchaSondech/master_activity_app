import 'package:flutter/material.dart';

/// 🎨 CustomPainter วาดลายจุด Bullet Journal (Subtle Dot-Grid Canvas Pattern)
class FocusCanvasDotGridPainter extends CustomPainter {
  final Color dotColor;
  final double spacing;
  final double radius;

  const FocusCanvasDotGridPainter({
    this.dotColor = const Color(0x183D405B),
    this.spacing = 18.0,
    this.radius = 1.2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = dotColor
      ..style = PaintingStyle.fill;

    for (double x = spacing; x < size.width; x += spacing) {
      for (double y = spacing; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant FocusCanvasDotGridPainter oldDelegate) => false;
}
