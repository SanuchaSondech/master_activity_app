import 'package:flutter/material.dart';
import 'app_theme_colors.dart';
import '../builtin/basic_light_colors.dart';

/// 🧩 Flutter ThemeExtension สำหรับส่งต่อ AppThemeColors ผ่าน ThemeData
class AppThemeColorsExtension extends ThemeExtension<AppThemeColorsExtension> {
  final AppThemeColors colors;

  const AppThemeColorsExtension(this.colors);

  @override
  ThemeExtension<AppThemeColorsExtension> copyWith({AppThemeColors? colors}) {
    return AppThemeColorsExtension(colors ?? this.colors);
  }

  @override
  ThemeExtension<AppThemeColorsExtension> lerp(
    covariant ThemeExtension<AppThemeColorsExtension>? other,
    double t,
  ) {
    if (other is! AppThemeColorsExtension) return this;
    return t < 0.5 ? this : other;
  }
}

/// Fallback colors
const AppThemeColors defaultFallbackColors = BasicLightColors();

/// 🌟 BuildContext Extension Helper สำหรับดึง AppThemeColors อย่างสะดวก
extension AppThemeContextX on BuildContext {
  AppThemeColors get colors =>
      Theme.of(this).extension<AppThemeColorsExtension>()?.colors ??
      defaultFallbackColors;
}
