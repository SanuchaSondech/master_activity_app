import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/base/app_theme_colors_extension.dart';

/// Button with text absorption and 4-pointed sparkle burst effect
class CozyDelightButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color? backgroundColor;
  final Future<void> Function() onAction;

  const CozyDelightButton({
    super.key,
    required this.label,
    required this.icon,
    this.backgroundColor,
    required this.onAction,
  });

  @override
  State<CozyDelightButton> createState() => _CozyDelightButtonState();
}

class _CozyDelightButtonState extends State<CozyDelightButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _textOffset;
  late Animation<double> _textOpacity;
  late Animation<double> _iconScale;
  late Animation<double> _burstProgress;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );

    // 1. Text slide and fade into icon (0.0 -> 0.35)
    _textOffset = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-1.2, 0.0),
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.35, curve: Curves.easeInBack),
      ),
    );

    _textOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.30, curve: Curves.easeIn),
      ),
    );

    // 2. Icon bounce (0.25 -> 0.65) using clamped curve to prevent TweenSequence bounds assert
    _iconScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.85), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.85, end: 1.35), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0), weight: 30),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.25, 0.65, curve: Curves.easeInOut),
      ),
    );

    // 3. Sparkle burst progress (0.60 -> 1.0)
    _burstProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.60, 1.0, curve: Curves.easeOutQuad),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    HapticFeedback.lightImpact();

    await _controller.forward();
    HapticFeedback.mediumImpact();

    await Future.delayed(const Duration(milliseconds: 100));
    if (mounted) {
      await widget.onAction();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final btnBg = widget.backgroundColor ?? colors.success;

    return RepaintBoundary(
      child: GestureDetector(
        onTap: _handleTap,
        child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final burstValue = _burstProgress.value;

          return CustomPaint(
            painter: SparkleBurstPainter(
              progress: burstValue,
              sparkleColor: colors.brassGold,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: btnBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colors.woodDark, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: colors.woodDark.withValues(alpha: 0.3),
                    offset: const Offset(0, 2),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Transform.scale(
                    scale: _iconScale.value,
                    child: Icon(widget.icon, color: Colors.white, size: 16),
                  ),
                  ClipRect(
                    child: SlideTransition(
                      position: _textOffset,
                      child: FadeTransition(
                        opacity: _textOpacity,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Text(
                            widget.label,
                            style: const TextStyle(
                              fontFamily: 'Prompt',
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                            ),
                          ),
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
      ),
    );
  }
}

/// Painter drawing 6 diamond sparkles bursting outward
class SparkleBurstPainter extends CustomPainter {
  final double progress;
  final Color sparkleColor;
  final Offset? centerOffset;

  SparkleBurstPainter({
    required this.progress,
    required this.sparkleColor,
    this.centerOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;

    final paint = Paint()
      ..color = sparkleColor.withValues(alpha: (1.0 - progress).clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;

    final center = centerOffset ?? Offset(size.width * 0.25, size.height / 2);
    final maxDistance = 28.0;
    final currentDistance = progress * maxDistance;
    final starSize = (1.0 - progress) * 4.5;

    for (int i = 0; i < 6; i++) {
      final angle = (i * 60) * (math.pi / 180);
      final px = center.dx + math.cos(angle) * currentDistance;
      final py = center.dy + math.sin(angle) * currentDistance;

      final path = Path()
        ..moveTo(px, py - starSize)
        ..lineTo(px + starSize * 0.35, py - starSize * 0.35)
        ..lineTo(px + starSize, py)
        ..lineTo(px + starSize * 0.35, py + starSize * 0.35)
        ..lineTo(px, py + starSize)
        ..lineTo(px - starSize * 0.35, py + starSize * 0.35)
        ..lineTo(px - starSize, py)
        ..lineTo(px - starSize * 0.35, py - starSize * 0.35)
        ..close();

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SparkleBurstPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.sparkleColor != sparkleColor;
  }
}
