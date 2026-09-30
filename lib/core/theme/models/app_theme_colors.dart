import 'package:flutter/material.dart';

/// 🎨 สัญญาบังคับแม่แบบของระบบสี (Abstract Contract - AppThemeColors)
/// กำหนดโทเค็นสีทั้งหมดที่ทุกพาเลทต้องมี
abstract class AppThemeColors {
  const AppThemeColors();

  Color get background;
  Color get surface;
  Color get surfaceVariant;
  Color get border;
  Color get divider;

  Color get textPrimary;
  Color get textSecondary;
  Color get textHint;
  Color get textDisabled;
  Color get textMuted;

  Color get primary;
  Color get primaryDark;
  Color get secondary;
  Color get accent;

  Color get woodDark;
  Color get woodFrame;
  Color get woodWarm;
  Color get woodMuted;
  Color get wallPaper;
  Color get brassGold;
  Color get butterToast;
  Color get stoneBase;
  Color get stoneDark;

  Color get success;
  Color get warning;
  Color get error;
  Color get errorLight;
  Color get danger;
  Color get holiday;
  Color get holidayBg;
  Color get holidayBorder;

  Color get buttonPrimary;
  Color get buttonPrimaryText;
  Color get buttonSecondary;
  Color get buttonDanger;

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
