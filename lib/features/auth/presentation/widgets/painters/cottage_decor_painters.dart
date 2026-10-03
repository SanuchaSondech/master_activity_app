import 'dart:math' as math;
import 'package:flutter/material.dart';

/// 🌲 Timber Post Plank Painter (Repeating alternating wood blocks)
class TimberPlankPainter extends CustomPainter {
  final Color timberLight;
  final Color timberDark;
  final Color woodDark;

  const TimberPlankPainter({
    required this.timberLight,
    required this.timberDark,
    required this.woodDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, size.height));
    const double blockHeight = 18.0;
    final int count = (size.height / blockHeight).ceil() + 1;

    final paintLight = Paint()..color = timberLight;
    final paintDark = Paint()..color = timberDark;
    final linePaint = Paint()
      ..color = woodDark.withValues(alpha: 0.4)
      ..strokeWidth = 1.2;

    for (int i = 0; i < count; i++) {
      final y = i * blockHeight;
      final paint = (i % 2 == 0) ? paintLight : paintDark;
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, blockHeight), paint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant TimberPlankPainter old) =>
      old.timberLight != timberLight ||
      old.timberDark != timberDark ||
      old.woodDark != woodDark;
}

/// 🌿 SVG Ivy Vines Climbing Painter
class IvyVinesPainter extends CustomPainter {
  final Color ivyStem;
  final Color ivyLeaf;
  final Color woodDark;

  const IvyVinesPainter({
    required this.ivyStem,
    required this.ivyLeaf,
    required this.woodDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stemPaint = Paint()
      ..color = ivyStem
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final leafFillPaint = Paint()..color = ivyLeaf;
    final leafBorderPaint = Paint()
      ..color = woodDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    final stemPath = Path()
      ..moveTo(5, 0)
      ..quadraticBezierTo(8, 20, 4, 45)
      ..quadraticBezierTo(0, 70, 7, 90);
    canvas.drawPath(stemPath, stemPaint);

    // 4 Rotated Botanical Leaves
    _drawLeaf(canvas, const Offset(7, 15), 25 * math.pi / 180, leafFillPaint, leafBorderPaint);
    _drawLeaf(canvas, const Offset(4, 32), -30 * math.pi / 180, leafFillPaint, leafBorderPaint);
    _drawLeaf(canvas, const Offset(8, 52), 20 * math.pi / 180, leafFillPaint, leafBorderPaint);
    _drawLeaf(canvas, const Offset(4, 74), -25 * math.pi / 180, leafFillPaint, leafBorderPaint);
  }

  void _drawLeaf(Canvas canvas, Offset center, double angle, Paint leafFillPaint, Paint leafBorderPaint) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final leafRect = Rect.fromCenter(center: Offset.zero, width: 7, height: 4);
    canvas.drawOval(leafRect, leafFillPaint);
    canvas.drawOval(leafRect, leafBorderPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant IvyVinesPainter old) =>
      old.ivyStem != ivyStem ||
      old.ivyLeaf != ivyLeaf ||
      old.woodDark != woodDark;
}

/// 🏮 Hanging Brass Lantern Painter (Swaying on Right Post)
class HangingLanternPainter extends CustomPainter {
  final Color woodDark;
  final Color woodFrame;
  final Color glassColor;
  final Color glowColor;

  const HangingLanternPainter({
    required this.woodDark,
    required this.woodFrame,
    required this.glassColor,
    required this.glowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final borderPaint = Paint()
      ..color = woodDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    // Curved Forged-Iron Bracket Arm reaching from right timber post (x=20)
    final bracketPaint = Paint()
      ..color = woodDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    // Wall mounting plate on the timber beam
    canvas.drawLine(const Offset(20, 0), const Offset(20, 10), Paint()..color = woodDark..strokeWidth = 2.5);
    // Sconce Arm reaching over to the lantern top ring
    final arm = Path()
      ..moveTo(20, 3)
      ..quadraticBezierTo(14, 0, 10, 3);
    canvas.drawPath(arm, bracketPaint);

    // Hanging Link Loop
    canvas.drawCircle(const Offset(10, 4), 2.0, bracketPaint);
    canvas.drawLine(const Offset(10, 6), const Offset(10, 9), Paint()..color = woodDark..strokeWidth = 1.5);

    // Lantern Cap / Roof (Tiered brass fairy-tale roof)
    final capPath = Path()
      ..moveTo(4, 9)
      ..lineTo(16, 9)
      ..lineTo(18, 14)
      ..lineTo(2, 14)
      ..close();
    canvas.drawPath(capPath, Paint()..color = woodFrame);
    canvas.drawPath(capPath, borderPaint);

    // Glass Chamber
    final glassPath = Path()
      ..moveTo(3.5, 14)
      ..lineTo(16.5, 14)
      ..lineTo(14.5, 29)
      ..lineTo(5.5, 29)
      ..close();
    canvas.drawPath(glassPath, Paint()..color = glassColor);
    canvas.drawPath(glassPath, borderPaint);

    // Warm Inner Lantern Flame Core
    canvas.drawCircle(const Offset(10, 21.5), 3.5, Paint()..color = glowColor);
    canvas.drawCircle(const Offset(10, 21.5), 1.5, Paint()..color = Colors.white.withValues(alpha: 0.9));

    // Base
    final baseRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(4.5, 29, 11, 4),
      const Radius.circular(1.5),
    );
    canvas.drawRRect(baseRect, Paint()..color = woodFrame);
    canvas.drawRRect(baseRect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant HangingLanternPainter old) {
    return old.woodDark != woodDark ||
        old.woodFrame != woodFrame ||
        old.glassColor != glassColor ||
        old.glowColor != glowColor;
  }
}

/// 🚪 Subtle Vertical Door Plank Lines
class DoorPlanksPainter extends CustomPainter {
  final Color doorPlanks;

  const DoorPlanksPainter({required this.doorPlanks});

  @override
  void paint(Canvas canvas, Size size) {
    final plankPaint = Paint()
      ..color = doorPlanks.withValues(alpha: 0.14)
      ..strokeWidth = 1.5;

    for (double x = 32.0; x < size.width; x += 32.0) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), plankPaint);
    }
  }

  @override
  bool shouldRepaint(covariant DoorPlanksPainter old) =>
      old.doorPlanks != doorPlanks;
}

/// 🌐 4-Color Google Vector Logo
class GoogleLogoPainter extends CustomPainter {
  const GoogleLogoPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width;
    final paint = Paint()..style = PaintingStyle.fill;

    // Blue
    paint.color = const Color(0xFF4285F4);
    final bluePath = Path()
      ..moveTo(s * 0.94, s * 0.51)
      ..lineTo(s * 0.5, s * 0.51)
      ..lineTo(s * 0.5, s * 0.69)
      ..lineTo(s * 0.75, s * 0.69)
      ..cubicTo(s * 0.73, s * 0.81, s * 0.63, s * 0.87, s * 0.5, s * 0.87)
      ..cubicTo(s * 0.35, s * 0.87, s * 0.22, s * 0.76, s * 0.17, s * 0.63)
      ..close();
    canvas.drawPath(bluePath, paint);

    // Red
    paint.color = const Color(0xFFEA4335);
    final redPath = Path()
      ..moveTo(s * 0.5, s * 0.13)
      ..cubicTo(s * 0.64, s * 0.13, s * 0.73, s * 0.19, s * 0.78, s * 0.24)
      ..lineTo(s * 0.91, s * 0.11)
      ..cubicTo(s * 0.80, s * 0.01, s * 0.66, 0, s * 0.5, 0)
      ..cubicTo(s * 0.28, 0, s * 0.10, s * 0.12, 0, s * 0.30)
      ..lineTo(s * 0.15, s * 0.42)
      ..cubicTo(s * 0.20, s * 0.25, s * 0.34, s * 0.13, s * 0.5, s * 0.13)
      ..close();
    canvas.drawPath(redPath, paint);

    // Yellow
    paint.color = const Color(0xFFFBBC05);
    final yellowPath = Path()
      ..moveTo(0, s * 0.30)
      ..cubicTo(0, s * 0.36, 0, s * 0.43, 0, s * 0.5)
      ..cubicTo(0, s * 0.57, 0, s * 0.64, 0, s * 0.70)
      ..lineTo(s * 0.15, s * 0.58)
      ..cubicTo(s * 0.14, s * 0.55, s * 0.14, s * 0.52, s * 0.14, s * 0.5)
      ..cubicTo(s * 0.14, s * 0.48, s * 0.14, s * 0.45, s * 0.15, s * 0.42)
      ..close();
    canvas.drawPath(yellowPath, paint);

    // Green
    paint.color = const Color(0xFF34A853);
    final greenPath = Path()
      ..moveTo(s * 0.5, s * 1.0)
      ..cubicTo(s * 0.66, s * 1.0, s * 0.80, s * 0.95, s * 0.89, s * 0.86)
      ..lineTo(s * 0.74, s * 0.74)
      ..cubicTo(s * 0.68, s * 0.79, s * 0.60, s * 0.82, s * 0.5, s * 0.82)
      ..cubicTo(s * 0.34, s * 0.82, s * 0.20, s * 0.71, s * 0.15, s * 0.58)
      ..lineTo(0, s * 0.70)
      ..cubicTo(s * 0.10, s * 0.88, s * 0.28, s * 1.0, s * 0.5, s * 1.0)
      ..close();
    canvas.drawPath(greenPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// ⛓️ Decorative Forged Iron Hinge Strap
class IronHingeStrap extends StatelessWidget {
  final Color? color;

  const IronHingeStrap({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 6,
      decoration: BoxDecoration(
        color: color ?? const Color(0xFF4A3E37),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

/// 🔩 Decorative Brass Plate Rivet
class PlateRivet extends StatelessWidget {
  final Color? rivetColor;
  final Color? borderColor;

  const PlateRivet({super.key, this.rivetColor, this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 4,
      height: 4,
      decoration: BoxDecoration(
        color: rivetColor ?? const Color(0xFFF4A261),
        shape: BoxShape.circle,
        border: Border.all(color: borderColor ?? const Color(0xFF4A3E37), width: 1),
      ),
    );
  }
}
