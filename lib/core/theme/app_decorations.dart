import 'dart:ui';
import 'package:flutter/material.dart';

/// คลาสรวมค่าการตกแต่ง UI (Design Tokens - Decorations)
/// เช่น ระยะห่าง (Spacing), เงา (Shadows), ความโค้งมน (BorderRadius) และ Glassmorphism
abstract class AppDecorations {
  // --- 1. ระยะห่างมาตรฐาน (Spacing Tokens) ---
  /// ระยะห่างเล็กมาก (4px)
  static const double spacingXs = 4.0;
  /// ระยะห่างเล็ก (8px)
  static const double spacingSm = 8.0;
  /// ระยะห่างปานกลาง (16px)
  static const double spacingMd = 16.0;
  /// ระยะห่างใหญ่ (24px)
  static const double spacingLg = 24.0;
  /// ระยะห่างใหญ่พิเศษ (32px)
  static const double spacingXl = 32.0;

  // --- 2. การตกแต่งการ์ดโพสต์อิท (Post-it Card Styling) ---
  /// เงาของการ์ดโพสต์อิทให้ความรู้สึกลอยนูนเป็นธรรมชาติ
  static const BoxShadow postitShadow = BoxShadow(
    color: Color(0x1A4A3E00),
    blurRadius: 8,
    offset: Offset(2, 4),
  );

  /// รัศมีความโค้งมนของมุมการ์ดโพสต์อิท (12px)
  static final BorderRadius postitRadius = BorderRadius.circular(12);

  // --- 3. การตกแต่งการ์ดกระจกฝ้า (Glassmorphic Card Styling) ---
  /// สีพื้นหลังการ์ดกระจก (ขาวโปร่งแสง 80%)
  static const Color glassCardColor = Color(0xCCFFFDF7);
  /// ระดับความเบลอของพื้นหลังกระจก
  static const double glassBlur = 10.0;

  /// สร้าง BoxDecoration สำหรับการ์ดสไตล์กระจกฝ้า (Frosted Glass)
  static BoxDecoration glassCardDecoration({BorderRadius? borderRadius}) {
    return BoxDecoration(
      color: glassCardColor,
      borderRadius: borderRadius ?? BorderRadius.circular(16),
      border: Border.all(
        color: const Color(0x80FFFFFF),
        width: 1,
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0F000000),
          blurRadius: 16,
          offset: Offset(0, 4),
        ),
      ],
    );
  }

  /// Widget ช่วยทำเอฟเฟกต์กระจกเบลอ (Glass Blur Filter) ให้กับ Widget ภายใน
  static Widget applyGlassBlur({required Widget child, double? blur}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: blur ?? glassBlur,
          sigmaY: blur ?? glassBlur,
        ),
        child: child,
      ),
    );
  }
}
