import 'dart:math';
import 'package:flutter/material.dart';

/// ⭕ CustomClipper สำหรับสร้างวงกลมทึบขยายตัว (Circular Reveal Path)
/// สกัดออกมาจาก CoreMasterCalendar ตาม Phase 2 Task 2.2.3
class CircularRevealClipper extends CustomClipper<Path> {
  final Offset center;
  final double fraction;

  CircularRevealClipper({
    required this.center,
    required this.fraction,
  });

  @override
  Path getClip(Size size) {
    final path = Path();
    if (fraction <= 0.0) {
      path.addOval(Rect.fromCircle(center: center, radius: 1.0));
      return path;
    }

    final double maxRadius = _calcMaxRadius(center, size);
    final double currentRadius = 1.0 + (maxRadius - 1.0) * fraction;

    path.addOval(Rect.fromCircle(center: center, radius: currentRadius));
    return path;
  }

  double _calcMaxRadius(Offset center, Size size) {
    final double d1 = sqrt(center.dx * center.dx + center.dy * center.dy);
    final double d2 = sqrt(pow(size.width - center.dx, 2) + center.dy * center.dy);
    final double d3 = sqrt(center.dx * center.dx + pow(size.height - center.dy, 2));
    final double d4 = sqrt(pow(size.width - center.dx, 2) + pow(size.height - center.dy, 2));
    return max(max(d1, d2), max(d3, d4));
  }

  @override
  bool shouldReclip(CircularRevealClipper oldClipper) =>
      oldClipper.fraction != fraction || oldClipper.center != center;
}

/// ⭕ Animated Circular Reveal Transition สำหรับคลุม Focus Mode View
class CircularRevealTransition extends StatelessWidget {
  final Animation<double> animation;
  final Offset center;
  final Widget child;

  const CircularRevealTransition({
    super.key,
    required this.animation,
    required this.center,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, c) {
        return ClipPath(
          clipper: CircularRevealClipper(
            center: center,
            fraction: animation.value,
          ),
          child: c,
        );
      },
      child: child,
    );
  }
}
