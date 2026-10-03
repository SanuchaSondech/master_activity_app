import 'package:flutter/material.dart';

/// 🏡 Precision Roof SVG Painter (Scaled from 326x150 prototype)
/// Handles chimney bricks, mortar, pointed gable triangular roof base,
/// strictly clipped rafter lines, scalloped shingles, timber overhang, and brass cat weathervane.
class CastleRoofPainter extends CustomPainter {
  final Color roofColor;
  final Color shingleColor;
  final Color woodDark;
  final Color woodWarm;
  final Color woodFrame;
  final Color brassGold;
  final Color butterToast;
  final Color chimneyCap;
  final Color chimneyBrick;

  const CastleRoofPainter({
    required this.roofColor,
    required this.shingleColor,
    required this.woodDark,
    required this.woodWarm,
    required this.woodFrame,
    required this.brassGold,
    required this.butterToast,
    required this.chimneyCap,
    required this.chimneyBrick,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 326.0;
    final scaleY = size.height / 148.0;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    final borderPaint = Paint()
      ..color = woodDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    // 1. Brick Chimney on Right
    final capRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(233, 20, 36, 8),
      const Radius.circular(2),
    );
    canvas.drawRRect(capRect, Paint()..color = chimneyCap);
    canvas.drawRRect(capRect, borderPaint);

    final chimneyRect = const Rect.fromLTWH(236, 28, 30, 70);
    canvas.drawRect(chimneyRect, Paint()..color = chimneyBrick);
    canvas.drawRect(chimneyRect, borderPaint);

    // Chimney Mortar Lines
    final mortarPaint = Paint()
      ..color = woodDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawLine(const Offset(236, 40), const Offset(266, 40), mortarPaint);
    canvas.drawLine(const Offset(236, 52), const Offset(266, 52), mortarPaint);
    canvas.drawLine(const Offset(236, 64), const Offset(266, 64), mortarPaint);

    canvas.drawLine(const Offset(251, 28), const Offset(251, 40), mortarPaint);
    canvas.drawLine(const Offset(244, 40), const Offset(244, 52), mortarPaint);
    canvas.drawLine(const Offset(258, 40), const Offset(258, 52), mortarPaint);
    canvas.drawLine(const Offset(251, 52), const Offset(251, 64), mortarPaint);

    // 2. Pointed Gable Roof Base
    final roofPath = Path()
      ..moveTo(163, 18)
      ..lineTo(318, 114)
      ..lineTo(8, 114)
      ..close();

    // 🛡️ STRICT ROOF CLIPPING: Guarantees 0% line overflow into the sky or beyond eaves
    canvas.save();
    canvas.clipPath(roofPath);

    // Roof Surface Fill
    canvas.drawPath(roofPath, Paint()..color = roofColor);

    // Rafter Shadow Lines & Scalloped Shingles (Inside Clipped Roof Boundary)
    final rafterPaint = Paint()
      ..color = shingleColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Peak center rafter stopping at top of dormer window (y = 42)
    canvas.drawLine(const Offset(163, 20), const Offset(163, 42), rafterPaint);

    // Row 1: Scalloped Wooden Shingles at y = 52
    // Left side: strictly bounded between roof edge (x ~ 114) and dormer window (x ~ 134)
    final shingleLeft1 = Path()
      ..moveTo(114, 52)
      ..quadraticBezierTo(124, 57, 134, 52);
    canvas.drawPath(shingleLeft1, rafterPaint);

    // Right side: strictly bounded between window (x ~ 192) and roof edge (x ~ 212)
    final shingleRight1 = Path()
      ..moveTo(192, 52)
      ..quadraticBezierTo(202, 57, 212, 52);
    canvas.drawPath(shingleRight1, rafterPaint);

    // Row 2: Horizontal Rafter Lines at y = 68 (framed between roof slope, window, and chimney)
    canvas.drawLine(const Offset(88, 68), const Offset(133, 68), rafterPaint);
    canvas.drawLine(const Offset(193, 68), const Offset(233, 68), rafterPaint);

    // Row 3: Scalloped Wooden Shingles at y = 76
    // Left side: 3 beautiful scallops between x = 75 and window x = 134
    final shingleLeft2 = Path()
      ..moveTo(75, 76)
      ..quadraticBezierTo(85, 81, 95, 76)
      ..quadraticBezierTo(105, 81, 115, 76)
      ..quadraticBezierTo(125, 81, 134, 76);
    canvas.drawPath(shingleLeft2, rafterPaint);

    // Right side: 2 scallops between window x = 192 and chimney wall x = 233
    final shingleRight2 = Path()
      ..moveTo(192, 76)
      ..quadraticBezierTo(202.5, 81, 213, 76)
      ..quadraticBezierTo(223, 81, 233, 76);
    canvas.drawPath(shingleRight2, rafterPaint);

    // Row 4: Horizontal Rafter Lines at y = 88 (above eaves overhang)
    canvas.drawLine(const Offset(56, 88), const Offset(133, 88), rafterPaint);
    canvas.drawLine(const Offset(193, 88), const Offset(233, 88), rafterPaint);

    canvas.restore();

    // Outer Timber Border of the Roof (drawn on top for crisp edge)
    canvas.drawPath(
      roofPath,
      Paint()
        ..color = woodDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeJoin = StrokeJoin.round,
    );

    // 3. Eaves Timber Overhang
    final eavesRRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(4, 112, 318, 18),
      const Radius.circular(5),
    );
    canvas.drawRRect(eavesRRect, Paint()..color = woodWarm);
    canvas.drawRRect(eavesRRect, borderPaint);

    // Warm Eaves Highlight Line
    final highlightPaint = Paint()
      ..color = butterToast.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(10, 117), const Offset(316, 117), highlightPaint);

    // 4. Brass Cat Weathervane atop Gable Peak
    final vanePaint = Paint()
      ..color = woodDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    canvas.drawLine(const Offset(163, 0), const Offset(163, 24), vanePaint);
    canvas.drawCircle(const Offset(163, 2), 3, Paint()..color = brassGold);
    canvas.drawCircle(const Offset(163, 2), 3, Paint()..color = woodDark..style = PaintingStyle.stroke..strokeWidth = 1.5);

    // Cat Silhouette on Weathervane (Cute cat with curled tail)
    final catVanePath = Path()
      ..moveTo(163 - 7, 6)
      ..quadraticBezierTo(163 - 9, 1, 163 - 5, 0)
      ..quadraticBezierTo(163 - 3, -3, 163 - 1, 0)
      ..quadraticBezierTo(163 + 2, -3, 163 + 4, 0)
      ..quadraticBezierTo(163 + 8, 1, 163 + 6, 6)
      ..lineTo(163 + 10, 5)
      ..quadraticBezierTo(163 + 12, 3, 163 + 11, 1)
      ..close();
    canvas.drawPath(catVanePath, Paint()..color = woodDark);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CastleRoofPainter old) {
    return old.roofColor != roofColor || old.shingleColor != shingleColor;
  }
}
