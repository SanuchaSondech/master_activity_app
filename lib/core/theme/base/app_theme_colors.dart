import 'package:flutter/material.dart';

/// 🎨 สัญญาบังคับแม่แบบของระบบสี (Abstract Contract - AppThemeColors)
/// กำหนด Color Tokens ครบทุกหมวดหมู่ที่ต้องมีในทุกธีม เพื่อรองรับ Dynamic Reactive Theme
abstract class AppThemeColors {
  const AppThemeColors();

  // 1. Backgrounds & Surfaces
  Color get background;
  Color get surface;
  Color get surfaceVariant;
  Color get border;
  Color get divider;

  // 2. Typography
  Color get textPrimary;
  Color get textSecondary;
  Color get textHint;
  Color get textDisabled;
  Color get textMuted;

  // 3. Brand & Atmosphere
  Color get primary;
  Color get primaryDark;
  Color get secondary;
  Color get accent;

  // 4. Storybook Furniture (หิ้งไม้/ขอนไม้/หิน)
  Color get woodDark;
  Color get woodFrame;
  Color get woodWarm;
  Color get woodMuted;
  Color get wallPaper;
  Color get brassGold;
  Color get butterToast;
  Color get stoneBase;
  Color get stoneDark;

  // 5. Semantic & Holidays
  Color get success;
  Color get warning;
  Color get error;
  Color get errorLight;
  Color get danger;
  Color get holiday;
  Color get holidayBg;
  Color get holidayBorder;

  // 6. Buttons
  Color get buttonPrimary;
  Color get buttonPrimaryText;
  Color get buttonSecondary;
  Color get buttonDanger;

  // 7. Post-it Colors
  Color get postitYellow;
  Color get postitYellowBorder;
  Color get postitYellowText;

  Color get postitPink;
  Color get postitPinkText;

  Color get postitGreen;
  Color get postitGreenText;

  Color get postitBlue;
  Color get postitBlueText;

  Color get postitPurple;
  Color get postitPurpleText;
}
