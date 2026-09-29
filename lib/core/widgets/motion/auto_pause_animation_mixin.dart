import 'dart:io' show Platform;
import 'package:flutter/widgets.dart';

/// ⚡ AutoPauseAnimationMixin
///
/// สถาปัตยกรรมประหยัดพลังงาน 3 ระดับตาม MOTION_DESIGN_SYSTEM.md:
/// 1. เมื่อสลับแอป / ล็อกจอ (`AppLifecycleState != resumed`) ➔ หยุด `ambientControllers` ทันที
/// 2. เมื่อกลับมาสู่แอป (`AppLifecycleState.resumed`) ➔ สั่ง `repeat(reverse: true)` แอนิเมชันคืนชีพ
/// 3. หลีกเลี่ยงการ repeat ในโหมด Test (`Platform.environment.containsKey('FLUTTER_TEST')`)
mixin AutoPauseAnimationMixin<T extends StatefulWidget> on State<T>, WidgetsBindingObserver {
  /// คอนโทรลเลอร์แอนิเมชัน Ambient ทั้งหมดที่ต้องการให้หยุด/เล่นตาม Lifecycle
  List<AnimationController> get ambientControllers;

  bool _isVisibleOnScreen = true;

  bool get isFlutterTest {
    bool isTest = false;
    assert(() {
      try {
        isTest = Platform.environment.containsKey('FLUTTER_TEST');
      } catch (_) {}
      return true;
    }());
    return isTest;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_isVisibleOnScreen && !isFlutterTest) {
        for (final controller in ambientControllers) {
          if (!controller.isAnimating) {
            controller.repeat(reverse: true);
          }
        }
      }
    } else {
      // 🛑 พักทันทีเมื่อพับแอป ไม่เปลืองแบตเตอรี่
      for (final controller in ambientControllers) {
        if (controller.isAnimating) {
          controller.stop();
        }
      }
    }
  }

  /// ปรับปรุงสถานะเมื่อหลุดพ้นหน้าจอ / มี Modal มาบดบัง
  void updateVisibility(double visibleFraction) {
    _isVisibleOnScreen = visibleFraction > 0.1;
    if (_isVisibleOnScreen) {
      if (!isFlutterTest) {
        for (final controller in ambientControllers) {
          if (!controller.isAnimating) {
            controller.repeat(reverse: true);
          }
        }
      }
    } else {
      for (final controller in ambientControllers) {
        if (controller.isAnimating) {
          controller.stop();
        }
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
