import 'package:flutter/material.dart';
import '../base/app_theme_colors.dart';
import '../basic/basic_colors.dart';

/// 🎨 โทเค็นสีโหมดสว่างเริ่มต้น (Basic / Cozy Classic Light Colors)
class BasicLightColors extends AppThemeColors {
  const BasicLightColors();

  // 1. Backgrounds & Surfaces
  @override
  Color get background => BasicColors.bgLight;

  @override
  Color get surface => BasicColors.surfaceLight;

  @override
  Color get surfaceVariant => const Color(0xFFF5EFE6);

  @override
  Color get border => BasicColors.border;

  @override
  Color get divider => BasicColors.divider;

  // 2. Typography
  @override
  Color get textPrimary => BasicColors.textPrimary;

  @override
  Color get textSecondary => BasicColors.textSecondary;

  @override
  Color get textHint => BasicColors.textHint;

  @override
  Color get textDisabled => BasicColors.textDisabled;

  @override
  Color get textMuted => BasicColors.textMuted;

  // 3. Brand & Atmosphere
  @override
  Color get primary => BasicColors.terracotta;

  @override
  Color get primaryDark => const Color(0xFFB3583F);

  @override
  Color get secondary => BasicColors.sage;

  @override
  Color get accent => const Color(0xFFD97736);

  // 4. Storybook Furniture
  @override
  Color get woodDark => BasicColors.woodDark;

  @override
  Color get woodFrame => BasicColors.woodFrame;

  @override
  Color get woodWarm => BasicColors.woodWarm;

  @override
  Color get woodMuted => BasicColors.woodMuted;

  @override
  Color get wallPaper => BasicColors.wallPaper;

  @override
  Color get brassGold => BasicColors.brassGold;

  @override
  Color get butterToast => BasicColors.butterToast;

  @override
  Color get stoneBase => BasicColors.stoneBase;

  @override
  Color get stoneDark => BasicColors.stoneDark;

  // 5. Semantic & Holidays
  @override
  Color get success => BasicColors.success;

  @override
  Color get warning => BasicColors.warning;

  @override
  Color get error => BasicColors.error;

  @override
  Color get errorLight => BasicColors.errorLight;

  @override
  Color get danger => BasicColors.danger;

  @override
  Color get holiday => BasicColors.holiday;

  @override
  Color get holidayBg => BasicColors.holidayBg;

  @override
  Color get holidayBorder => BasicColors.holidayBorder;

  // 6. Buttons
  @override
  Color get buttonPrimary => BasicColors.buttonPrimary;

  @override
  Color get buttonPrimaryText => BasicColors.buttonPrimaryText;

  @override
  Color get buttonSecondary => BasicColors.buttonSecondary;

  @override
  Color get buttonDanger => BasicColors.buttonDanger;

  // 7. Post-it Colors
  @override
  Color get postitYellow => BasicColors.postitYellow;

  @override
  Color get postitYellowBorder => BasicColors.postitYellowBorder;

  @override
  Color get postitYellowText => BasicColors.postitYellowText;

  @override
  Color get postitPink => BasicColors.postitPink;

  @override
  Color get postitPinkText => BasicColors.postitPinkText;

  @override
  Color get postitGreen => BasicColors.postitGreen;

  @override
  Color get postitGreenText => BasicColors.postitGreenText;

  @override
  Color get postitBlue => BasicColors.postitBlue;

  @override
  Color get postitBlueText => BasicColors.postitBlueText;

  @override
  Color get postitPurple => BasicColors.postitPurple;

  @override
  Color get postitPurpleText => BasicColors.postitPurpleText;
}
