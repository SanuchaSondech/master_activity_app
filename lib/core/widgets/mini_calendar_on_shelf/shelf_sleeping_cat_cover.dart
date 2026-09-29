import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../utils/app_assets.dart';
import '../motion/auto_pause_animation_mixin.dart';

/// 🐱 แมวตัวยาวนอนบังหิ้งปฏิทินขณะโหลดข้อมูล (Shelf Sleeping Cat Cover)
/// ป้องกันไม่ให้ผู้ใช้เห็นหิ้งโล่งๆ ตอนเข้าแอปและซิงค์กับ Server
/// พร้อม Breathing Loop, Floating Zzz, และ Slide-Out แอนิเมชันเมื่อโหลดเสร็จ
class ShelfSleepingCatCover extends StatefulWidget {
  final bool isLoading;
  final VoidCallback? onDismissed;

  const ShelfSleepingCatCover({
    super.key,
    required this.isLoading,
    this.onDismissed,
  });

  @override
  State<ShelfSleepingCatCover> createState() => _ShelfSleepingCatCoverState();
}

class _ShelfSleepingCatCoverState extends State<ShelfSleepingCatCover>
    with TickerProviderStateMixin, WidgetsBindingObserver, AutoPauseAnimationMixin {
  // 🌬️ ตัวควบคุมแอนิเมชันหายใจเบาๆ (Breathing Ambient Loop)
  late AnimationController _breatheController;
  late Animation<double> _breatheAnimation;

  // 🚪 ตัวควบคุมแอนิเมชันเลื่อนตัวออกไปด้านข้างเมื่อโหลดเสร็จ (Slide Out Dismiss)
  late AnimationController _slideOutController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  bool _isDismissed = false;

  @override
  List<AnimationController> get ambientControllers => [_breatheController];

  @override
  void initState() {
    super.initState();

    // 1. แอนิเมชันหายใจ (Breathing Loop)
    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _breatheAnimation = Tween<double>(begin: 1.0, end: 1.035).animate(
      CurvedAnimation(
        parent: _breatheController,
        curve: Curves.easeInOutSine,
      ),
    );

    // หลีกเลี่ยง repeat ในโหมด Test เพื่อไม่ให้ pumpAndSettle ค้าง
    final isTestMode = Platform.environment.containsKey('FLUTTER_TEST');
    if (!isTestMode) {
      _breatheController.repeat(reverse: true);
    }

    // 2. แอนิเมชันสไลด์ตัวออก (Slide Out Transition)
    _slideOutController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-1.4, 0.0), // สไลด์หลบไปทางซ้ายมือออกนอกจอ (ตามทิศทางหัวแมวที่หันไปทางซ้าย)
    ).animate(CurvedAnimation(
      parent: _slideOutController,
      curve: Curves.easeInOutCubic,
    ));

    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _slideOutController,
        curve: Curves.easeInQuad,
      ),
    );

    _slideOutController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) {
          setState(() {
            _isDismissed = true;
          });
          widget.onDismissed?.call();
        }
      }
    });

    _isDismissed = !widget.isLoading;

    // หากเริ่มต้นมาข้อมูลพร้อมแล้วตั้งแต่แรก ไม่ต้องแสดงแอนิเมชันซ้ำ
    if (_isDismissed) {
      _slideOutController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant ShelfSleepingCatCover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLoading && !widget.isLoading && !_isDismissed) {
      _triggerSlideOut();
    } else if (!oldWidget.isLoading && widget.isLoading) {
      if (mounted) {
        setState(() {
          _isDismissed = false;
        });
        _slideOutController.reset();
        final isTestMode = Platform.environment.containsKey('FLUTTER_TEST');
        if (!isTestMode) {
          _breatheController.repeat(reverse: true);
        }
      }
    }
  }

  void _triggerSlideOut() {
    if (!_slideOutController.isAnimating && !_isDismissed) {
      _breatheController.stop();
      _slideOutController.forward();
    }
  }

  @override
  void dispose() {
    _breatheController.dispose();
    _slideOutController.dispose();
    super.dispose();
  }

  void _handleCatTap() {
    if (_isDismissed || _slideOutController.isAnimating) return;
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    if (_isDismissed) {
      return const SizedBox.shrink();
    }

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: GestureDetector(
          onTap: _handleCatTap,
          behavior: HitTestBehavior.translucent,
          child: AnimatedBuilder(
            animation: _breatheAnimation,
            builder: (context, child) {
              return Transform.scale(
                scaleY: _breatheAnimation.value,
                alignment: Alignment.bottomCenter,
                child: child,
              );
            },
            child: SizedBox(
              height: 64,
              width: double.infinity,
              child: Center(
                child: SvgPicture.asset(
                  AppAssets.shelf.longSleepingCat,
                  height: 64,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
