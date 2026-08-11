import 'dart:ui';
import 'package:flutter/material.dart';

abstract class AppDecorations {
  // Spacing Tokens
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;

  // Post-it Card Styling
  static const BoxShadow postitShadow = BoxShadow(
    color: Color(0x1A4A3E00),
    blurRadius: 8,
    offset: Offset(2, 4),
  );

  static final BorderRadius postitRadius = BorderRadius.circular(12);

  // Glassmorphic Card Styling
  static const Color glassCardColor = Color(0xCCFFFDF7);
  static const double glassBlur = 10.0;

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

  // Backdrop filter helper for Glassmorphism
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
