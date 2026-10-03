import 'package:flutter/material.dart';

/// 🐱 Unified Masterpiece Attic Window & Chibi Cat Mascot Painter
/// Vector atom rendering the circular storybook window, glowing warm pane,
/// chubby chibi cat head contour, dynamic breed fur/stripes/eyes, and animated paws with toe beans.
class CatMascotPainter extends CustomPainter {
  final Color woodDark;
  final Color woodWarm;
  final Color catFur;
  final Color catInnerEar;
  final Color catStripe;
  final Color catBlush;
  final Color catNose;
  final Color catEye;
  final double breatheY;
  final bool isBlinking;
  final Offset leftPawOffset;
  final Offset rightPawOffset;
  final bool showPinkBeans;
  final bool lookingDown;
  final double tailAngle;

  CatMascotPainter({
    required this.woodDark,
    required this.woodWarm,
    required this.catFur,
    required this.catInnerEar,
    required this.catStripe,
    required this.catBlush,
    required this.catNose,
    required this.catEye,
    required this.windowFrameIvory,
    required this.windowGlowInner,
    required this.windowGlowOuter,
    required this.catPawBeans,
    required this.breatheY,
    required this.isBlinking,
    required this.leftPawOffset,
    required this.rightPawOffset,
    required this.showPinkBeans,
    required this.lookingDown,
    this.tailAngle = 0.0,
  });

  final Color windowFrameIvory;
  final Color windowGlowInner;
  final Color windowGlowOuter;
  final Color catPawBeans;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2; // 32
    final cy = size.height / 2; // 32

    final borderPaint = Paint()
      ..color = woodDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // 1. Outer Warm Ivory Window Ring (Storybook Frame)
    canvas.drawCircle(Offset(cx, cy), 28, Paint()..color = windowFrameIvory);
    canvas.drawCircle(
      Offset(cx, cy),
      28,
      Paint()
        ..color = woodDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // 2. Inner Cozy Glow Window Pane
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [windowGlowInner, windowGlowOuter],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 24));
    canvas.drawCircle(Offset(cx, cy), 24, glowPaint);

    // Subtle Window Panes (Short ticks at top, left, right)
    final mullionPaint = Paint()
      ..color = woodDark.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx, cy - 24), Offset(cx, cy - 17), mullionPaint);
    canvas.drawLine(Offset(cx - 24, cy), Offset(cx - 17, cy), mullionPaint);
    canvas.drawLine(Offset(cx + 17, cy), Offset(cx + 24, cy), mullionPaint);

    // 🐾 2.5 Balcony Cat Tail (Swaying tail behind window sill: -8° to +12°)
    canvas.save();
    // Pivot at base of tail near right edge of inner sill
    canvas.translate(cx + 14, cy + 18);
    canvas.rotate(tailAngle);
    final tailPath = Path()
      ..moveTo(0, 0)
      ..cubicTo(4, -8, 8, -14, 5, -19)
      ..cubicTo(3, -22, -1, -21, 0, -18)
      ..cubicTo(2, -14, -1, -8, -3, 0)
      ..close();
    canvas.drawPath(tailPath, Paint()..color = catFur);
    canvas.drawPath(
      tailPath,
      Paint()
        ..color = woodDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.restore();

    // 3. Cat Chest & Bib (Peeking from behind window sill)
    final chestPaint = Paint()..color = Colors.white;
    final chestRect = Rect.fromCenter(center: Offset(cx, cy + 13), width: 20, height: 14);
    canvas.drawOval(chestRect, chestPaint);

    // 4. Cat Head & Ears (Continuous Chibi Silhouette with Breathe/Jump Y)
    final hx = cx;
    final hy = cy - 2.5 + breatheY;

    // Single unified contour for Head + Left Ear + Right Ear (Zero Glue Seams)
    final headContour = Path()
      // Start at top center of head (between ears)
      ..moveTo(hx - 3.5, hy - 9.0)
      // Left ear inner slope
      ..quadraticBezierTo(hx - 7.5, hy - 13.0, hx - 10.5, hy - 18.0)
      // Left ear rounded tip
      ..quadraticBezierTo(hx - 12.0, hy - 19.5, hx - 13.5, hy - 17.5)
      // Left ear outer slope
      ..quadraticBezierTo(hx - 15.5, hy - 9.0, hx - 13.5, hy - 3.0)
      // Left chubby chibi cheek
      ..quadraticBezierTo(hx - 17.0, hy + 4.5, hx - 13.5, hy + 10.0)
      // Chin bottom (tucked behind wooden sill)
      ..quadraticBezierTo(hx, hy + 14.0, hx + 13.5, hy + 10.0)
      // Right chubby cheek
      ..quadraticBezierTo(hx + 17.0, hy + 4.5, hx + 13.5, hy - 3.0)
      // Right ear outer slope
      ..quadraticBezierTo(hx + 15.5, hy - 9.0, hx + 13.5, hy - 17.5)
      // Right ear rounded tip
      ..quadraticBezierTo(hx + 12.0, hy - 19.5, hx + 10.5, hy - 18.0)
      // Right ear inner slope
      ..quadraticBezierTo(hx + 7.5, hy - 13.0, hx + 3.5, hy - 9.0)
      // Head crown curve
      ..quadraticBezierTo(hx, hy - 10.0, hx - 3.5, hy - 9.0)
      ..close();

    // Cat fur fill (Dynamic according to theme: Honey Ginger for Terracotta, Cream/Silver for Sage)
    canvas.drawPath(headContour, Paint()..color = catFur);
    canvas.drawPath(headContour, borderPaint);

    // Inner Ears (Dynamic soft blush according to theme)
    final innerEarFill = Paint()..color = catInnerEar;

    final leftInner = Path()
      ..moveTo(hx - 6.0, hy - 7.5)
      ..quadraticBezierTo(hx - 9.5, hy - 12.0, hx - 11.5, hy - 16.0)
      ..quadraticBezierTo(hx - 13.0, hy - 9.5, hx - 12.0, hy - 4.5)
      ..close();
    canvas.drawPath(leftInner, innerEarFill);

    final rightInner = Path()
      ..moveTo(hx + 6.0, hy - 7.5)
      ..quadraticBezierTo(hx + 9.5, hy - 12.0, hx + 11.5, hy - 16.0)
      ..quadraticBezierTo(hx + 13.0, hy - 9.5, hx + 12.0, hy - 4.5)
      ..close();
    canvas.drawPath(rightInner, innerEarFill);

    // Tiny white ear fluff
    final fluffPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(hx - 12.0, hy - 5.5), Offset(hx - 8.5, hy - 6.5), fluffPaint);
    canvas.drawLine(Offset(hx + 12.0, hy - 5.5), Offset(hx + 8.5, hy - 6.5), fluffPaint);

    // Tabby Forehead Stripes (Dynamic according to theme: Amber for Terracotta, Sage-Forest for Sage)
    final stripePaint = Paint()
      ..color = catStripe
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(hx, hy - 7.5), Offset(hx, hy - 3.5), stripePaint);
    canvas.drawLine(Offset(hx - 3.2, hy - 6.8), Offset(hx - 2.2, hy - 3.5), stripePaint);
    canvas.drawLine(Offset(hx + 3.2, hy - 6.8), Offset(hx + 2.2, hy - 3.5), stripePaint);

    // Fluffy White Muzzle (Two overlapping soft rounded cheeks)
    final muzzlePaint = Paint()..color = Colors.white;
    canvas.drawOval(Rect.fromCenter(center: Offset(hx - 3.6, hy + 5.2), width: 9.2, height: 7.0), muzzlePaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(hx + 3.6, hy + 5.2), width: 9.2, height: 7.0), muzzlePaint);

    // Soft Rosy Cheeks Blush (Dynamic peach or rose blush)
    final blushPaint = Paint()..color = catBlush;
    canvas.drawCircle(Offset(hx - 9.5, hy + 4.2), 3.0, blushPaint);
    canvas.drawCircle(Offset(hx + 9.5, hy + 4.2), 3.0, blushPaint);

    // Nose (Delicate Pink Triangle)
    final nosePath = Path()
      ..moveTo(hx, hy + 4.0)
      ..lineTo(hx - 1.5, hy + 2.4)
      ..lineTo(hx + 1.5, hy + 2.4)
      ..close();
    canvas.drawPath(nosePath, Paint()..color = catNose);

    // W-Shaped Kitty Smile (":3")
    final mouthPaint = Paint()
      ..color = woodDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    final mouthPath = Path()
      ..moveTo(hx - 3.2, hy + 5.8)
      ..quadraticBezierTo(hx - 1.6, hy + 7.2, hx, hy + 5.2)
      ..quadraticBezierTo(hx + 1.6, hy + 7.2, hx + 3.2, hy + 5.8);
    canvas.drawPath(mouthPath, mouthPaint);

    // Whisker lines (Delicate curved whiskers)
    final whiskerPaint = Paint()
      ..color = woodDark.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(hx - 8.5, hy + 3.5), Offset(hx - 17.5, hy + 2.2), whiskerPaint);
    canvas.drawLine(Offset(hx - 8.5, hy + 6.0), Offset(hx - 16.5, hy + 7.0), whiskerPaint);

    canvas.drawLine(Offset(hx + 8.5, hy + 3.5), Offset(hx + 17.5, hy + 2.2), whiskerPaint);
    canvas.drawLine(Offset(hx + 8.5, hy + 6.0), Offset(hx + 16.5, hy + 7.0), whiskerPaint);

    // Eyes (Anime Sparkling Catchlight or Blinking Happy Curves)
    final eyeY = lookingDown ? (hy + 0.8) : (hy - 0.8);

    if (isBlinking) {
      final blinkPaint = Paint()
        ..color = woodDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;

      final leftBlink = Path()
        ..moveTo(hx - 7.0, eyeY)
        ..quadraticBezierTo(hx - 4.5, eyeY - 2.4, hx - 2.0, eyeY);
      canvas.drawPath(leftBlink, blinkPaint);

      final rightBlink = Path()
        ..moveTo(hx + 2.0, eyeY)
        ..quadraticBezierTo(hx + 4.5, eyeY - 2.4, hx + 7.0, eyeY);
      canvas.drawPath(rightBlink, blinkPaint);
    } else {
      // Big Anime Cocoa / Emerald Eyes (Dynamic according to theme)
      final eyePaint = Paint()..color = catEye;
      canvas.drawOval(Rect.fromCenter(center: Offset(hx - 4.8, eyeY), width: 4.4, height: 5.4), eyePaint);
      canvas.drawOval(Rect.fromCenter(center: Offset(hx + 4.8, eyeY), width: 4.4, height: 5.4), eyePaint);

      // Primary Sparkle Catchlights
      final spark = Paint()..color = Colors.white;
      canvas.drawCircle(Offset(hx - 5.6, eyeY - 1.2), 1.1, spark);
      canvas.drawCircle(Offset(hx + 4.0, eyeY - 1.2), 1.1, spark);

      // Secondary Tiny Sparkles
      canvas.drawCircle(Offset(hx - 3.8, eyeY + 1.2), 0.55, spark);
      canvas.drawCircle(Offset(hx + 5.8, eyeY + 1.2), 0.55, spark);
    }

    // 5. Wooden Window Sill Ledge (Honey Oak Shelf at Bottom)
    final sillRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 24, cy + 17.5, 48, 7.0),
      const Radius.circular(3.5),
    );
    canvas.drawRRect(sillRRect, Paint()..color = woodWarm);
    canvas.drawRRect(
      sillRRect,
      Paint()
        ..color = woodDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Warm Golden Highlight Line on Sill
    final sillHighlight = Paint()
      ..color = const Color(0xFFFFF1C5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - 20.5, cy + 19.2), Offset(cx + 20.5, cy + 19.2), sillHighlight);

    // 6. Interactive Marshmallow Paws
    _drawPaw(
      canvas: canvas,
      center: Offset(cx - 9.5 + leftPawOffset.dx, cy + 17.5 + leftPawOffset.dy),
      borderPaint: borderPaint,
      showBeans: showPinkBeans,
    );

    _drawPaw(
      canvas: canvas,
      center: Offset(cx + 9.5 + rightPawOffset.dx, cy + 17.5 + rightPawOffset.dy),
      borderPaint: borderPaint,
      showBeans: showPinkBeans,
    );
  }

  void _drawPaw({
    required Canvas canvas,
    required Offset center,
    required Paint borderPaint,
    required bool showBeans,
  }) {
    final pawPaint = Paint()..color = Colors.white;
    final pawRect = Rect.fromCenter(center: center, width: 11.5, height: 8.5);

    canvas.drawOval(pawRect, pawPaint);
    canvas.drawOval(
      pawRect,
      Paint()
        ..color = woodDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Subtle claw/toe indentation lines
    if (!showBeans) {
      final toePaint = Paint()
        ..color = woodDark.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawLine(Offset(center.dx - 1.8, center.dy - 1.5), Offset(center.dx - 1.8, center.dy + 2.5), toePaint);
      canvas.drawLine(Offset(center.dx + 1.8, center.dy - 1.5), Offset(center.dx + 1.8, center.dy + 2.5), toePaint);
    } else {
      // Adorable Pink Toe Beans when paws are raised
      final beanPaint = Paint()..color = catPawBeans;
      // Main Center Pad (Cute inverted heart/oval)
      canvas.drawOval(
        Rect.fromCenter(center: Offset(center.dx, center.dy + 0.8), width: 4.8, height: 3.8),
        beanPaint,
      );
      // 3 Tiny Toe Beans
      canvas.drawCircle(Offset(center.dx - 2.8, center.dy - 2.2), 1.1, beanPaint);
      canvas.drawCircle(Offset(center.dx, center.dy - 2.8), 1.1, beanPaint);
      canvas.drawCircle(Offset(center.dx + 2.8, center.dy - 2.2), 1.1, beanPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CatMascotPainter old) {
    return old.breatheY != breatheY ||
        old.isBlinking != isBlinking ||
        old.leftPawOffset != leftPawOffset ||
        old.rightPawOffset != rightPawOffset ||
        old.showPinkBeans != showPinkBeans ||
        old.lookingDown != lookingDown ||
        old.tailAngle != tailAngle ||
        old.catFur != catFur ||
        old.catInnerEar != catInnerEar ||
        old.catStripe != catStripe ||
        old.catBlush != catBlush ||
        old.catNose != catNose ||
        old.catEye != catEye ||
        old.windowFrameIvory != windowFrameIvory ||
        old.windowGlowInner != windowGlowInner ||
        old.windowGlowOuter != windowGlowOuter ||
        old.catPawBeans != catPawBeans;
  }
}
