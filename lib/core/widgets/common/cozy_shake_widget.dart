import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 📳 Widget สั่นเตือนเบา ๆ เมื่อเกิด Validation Error (Micro-Interaction Shake)
class CozyShakeWidget extends StatefulWidget {
  final Widget child;
  final double shakeOffset;
  final int shakeCount;
  final Duration duration;

  const CozyShakeWidget({
    super.key,
    required this.child,
    this.shakeOffset = 6.0,
    this.shakeCount = 3,
    this.duration = const Duration(milliseconds: 350),
  });

  @override
  State<CozyShakeWidget> createState() => CozyShakeWidgetState();
}

class CozyShakeWidgetState extends State<CozyShakeWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _controller.reset();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 🚀 เรียกใช้งานอนิเมชั่นสั่น พร้อม Haptic Feedback เบา ๆ
  void shake() {
    HapticFeedback.lightImpact();
    _controller.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final double progress = _controller.value;
        final double offset = sin(progress * pi * 2 * widget.shakeCount) *
            widget.shakeOffset *
            (1.0 - progress);
        return Transform.translate(
          offset: Offset(offset, 0),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
