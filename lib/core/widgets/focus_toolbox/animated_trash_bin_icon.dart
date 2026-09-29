import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/base/app_theme_colors_extension.dart';

/// Animated Trash Bin Icon with pivoting lid (-28 deg) and dust puff particles
class AnimatedTrashBinIcon extends StatefulWidget {
  final bool isHovered;
  final bool isDropped;

  const AnimatedTrashBinIcon({
    super.key,
    required this.isHovered,
    this.isDropped = false,
  });

  @override
  State<AnimatedTrashBinIcon> createState() => _AnimatedTrashBinIconState();
}

class _AnimatedTrashBinIconState extends State<AnimatedTrashBinIcon>
    with TickerProviderStateMixin {
  late AnimationController _lidController;
  late Animation<double> _lidAngle;

  late AnimationController _dustController;
  late Animation<double> _dustProgress;

  @override
  void initState() {
    super.initState();
    // Lid open/close controller (180ms)
    _lidController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );

    // Lid angle: 0.0 (closed) to -0.48 rad (~ -28 deg open)
    _lidAngle = Tween<double>(begin: 0.0, end: -0.48).animate(
      CurvedAnimation(
        parent: _lidController,
        curve: Curves.elasticOut,
        reverseCurve: Curves.easeOutQuad,
      ),
    );

    // Dust puff burst controller (220ms)
    _dustController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );

    _dustProgress = CurvedAnimation(
      parent: _dustController,
      curve: Curves.easeOutQuad,
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedTrashBinIcon oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isHovered != oldWidget.isHovered) {
      if (widget.isHovered) {
        _lidController.forward();
      } else {
        _lidController.reverse();
      }
    }

    if (widget.isDropped && !oldWidget.isDropped) {
      // Drop happened: slam lid shut and trigger dust puff burst
      _lidController.animateTo(0.0,
          duration: const Duration(milliseconds: 140), curve: Curves.bounceOut);
      _dustController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _lidController.dispose();
    _dustController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final activeColor = colors.danger;
    final idleColor = colors.danger.withValues(alpha: 0.6);
    final binColor = widget.isHovered ? activeColor : idleColor;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([_lidController, _dustController]),
        builder: (context, _) {
          return CustomPaint(
            painter: DustPuffPainter(progress: _dustProgress.value),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // 1. Trash bin body
                  Positioned(
                    bottom: 3,
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 38,
                      color: binColor,
                    ),
                  ),

                  // 2. Trash lid pivot (pivots from bottom left)
                  Positioned(
                    top: 5,
                    left: 8,
                    child: Transform.rotate(
                      angle: _lidAngle.value,
                      alignment: Alignment.bottomLeft,
                      child: Container(
                        width: 32,
                        height: 5,
                        decoration: BoxDecoration(
                          color: binColor,
                          borderRadius: BorderRadius.circular(2.5),
                          boxShadow: widget.isHovered
                              ? [
                                  BoxShadow(
                                    color: activeColor.withValues(alpha: 0.4),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Painter drawing 5 expanding dust puffs when the lid slams shut
class DustPuffPainter extends CustomPainter {
  final double progress;

  DustPuffPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;

    final paint = Paint()
      ..color = Colors.white.withValues(alpha: ((1.0 - progress) * 0.85).clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height * 0.35);
    final distance = progress * 24.0;
    final puffRadius = (1.0 - progress) * 5.0;

    for (int i = 0; i < 5; i++) {
      final angle = (i * 45 - 90) * (math.pi / 180);
      final px = center.dx + math.cos(angle) * distance;
      final py = center.dy + math.sin(angle) * (distance * 0.6);
      canvas.drawCircle(Offset(px, py), puffRadius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant DustPuffPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
