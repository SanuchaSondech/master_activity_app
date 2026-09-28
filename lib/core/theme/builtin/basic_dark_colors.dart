import 'package:flutter/material.dart';
import '../base/app_theme_colors.dart';
import '../basic/basic_colors.dart';

/// 🌙 โทเค็นสีโหมดมืดเริ่มต้น (Basic / Cozy Classic Dark Colors)
/// ปรับพื้นหลังให้อบอุ่นแบบ Cozy Night (#1E1B18) โดยคงคอนทราสต์ชัดเจน สบายตา
class BasicDarkColors extends AppThemeColors {
  const BasicDarkColors();

  // 1. Backgrounds & Surfaces
  @override
  Color get background => BasicColors.bgDark; // #1E1B18

  @override
  Color get surface => BasicColors.surfaceDark; // #2A2622

  @override
  Color get surfaceVariant => const Color(0xFF35302B);

  @override
  Color get border => const Color(0xFF453F39);

  @override
  Color get divider => const Color(0xFF38322C);

  // 2. Typography
  @override
  Color get textPrimary => const Color(0xFFF7F4EF);

  @override
  Color get textSecondary => const Color(0xFFC4BBB2);

  @override
  Color get textHint => const Color(0xFF7E756B);

  @override
  Color get textDisabled => const Color(0xFF5A534C);

  @override
  Color get textMuted => const Color(0xFF9E958C);

  // 3. Brand & Atmosphere
  @override
  Color get primary => const Color(0xFFF28F74); // Lighter terracotta for dark mode

  @override
  Color get primaryDark => const Color(0xFFE07A5F);

  @override
  Color get secondary => const Color(0xFF99C7B1);

  @override
  Color get accent => const Color(0xFFE59052);

  // 4. Storybook Furniture
  @override
  Color get woodDark => const Color(0xFF302722);

  @override
  Color get woodFrame => const Color(0xFF5C3F2B);

  @override
  Color get woodWarm => const Color(0xFF966C44);

  @override
  Color get woodMuted => const Color(0xFF6B5C50);

  @override
  Color get wallPaper => const Color(0xFF28231E);

  @override
  Color get brassGold => const Color(0xFFF7B67A);

  @override
  Color get butterToast => const Color(0xFFEBD49A);

  @override
  Color get stoneBase => const Color(0xFF5E534A);

  @override
  Color get stoneDark => const Color(0xFF423932);

  // 5. Semantic & Holidays
  @override
  Color get success => const Color(0xFF94C7AF);

  @override
  Color get warning => const Color(0xFFF5D69F);

  @override
  Color get error => const Color(0xFFE55D5D);

  @override
  Color get errorLight => const Color(0xFFF28B82);

  @override
  Color get danger => const Color(0xFFE55D5D);

  @override
  Color get holiday => const Color(0xFFA89F9A);

  @override
  Color get holidayBg => const Color(0xFF2E2925);

  @override
  Color get holidayBorder => const Color(0xFF453F39);

  // 6. Buttons
  @override
  Color get buttonPrimary => const Color(0xFFE07A5F);

  @override
  Color get buttonPrimaryText => Colors.white;

  @override
  Color get buttonSecondary => const Color(0xFF35302B);

  @override
  Color get buttonDanger => const Color(0xFFE55D5D);

  // 7. Post-it Colors (Adjusted slightly for dark surface while preserving pastel vibe)
  @override
  Color get postitYellow => const Color(0xFF473E1E);

  @override
  Color get postitYellowBorder => const Color(0xFF7A6B32);

  @override
  Color get postitYellowText => const Color(0xFFFEF08A);

  @override
  Color get postitPink => const Color(0xFF4A2B27);

  @override
  Color get postitPinkText => const Color(0xFFFFD6BA);

  @override
  Color get postitGreen => const Color(0xFF1E382E);

  @override
  Color get postitGreenText => const Color(0xFFD8E2DC);

  @override
  Color get postitBlue => const Color(0xFF223647);

  @override
  Color get postitBlueText => const Color(0xFFBEE1E6);

  @override
  Color get postitPurple => const Color(0xFF3B254A);

  @override
  Color get postitPurpleText => const Color(0xFFE0C3FC);
}
