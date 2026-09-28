import 'package:flutter/material.dart';
import 'base/app_theme_colors.dart';
import 'base/app_theme_colors_extension.dart';
import 'base/cat_mascot_tokens.dart';

/// 📦 คลาสบันเดิลของธีม (Theme Bundle)
/// รวบรวมทั้งชุดสีโหมด Light, Dark, ข้อมูล Cat Mascot และ Metadata ประจำธีม
class AppThemeBundle {
  final String key;
  final String name;
  final AppThemeColors light;
  final AppThemeColors dark;
  final CatMascotTokens cat;

  const AppThemeBundle({
    required this.key,
    required this.name,
    required this.light,
    required this.dark,
    required this.cat,
  });

  /// แปลงเป็น ThemeData สำหรับ Flutter MaterialApp
  ThemeData toThemeData({required bool isDark}) {
    final colors = isDark ? dark : light;

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: colors.background,
      colorScheme: isDark
          ? ColorScheme.dark(
              primary: colors.primary,
              secondary: colors.secondary,
              surface: colors.surface,
              error: colors.error,
              onPrimary: colors.buttonPrimaryText,
              onSurface: colors.textPrimary,
            )
          : ColorScheme.light(
              primary: colors.primary,
              secondary: colors.secondary,
              surface: colors.surface,
              error: colors.error,
              onPrimary: colors.buttonPrimaryText,
              onSurface: colors.textPrimary,
            ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      dividerColor: colors.divider,
      extensions: [
        AppThemeColorsExtension(colors),
      ],
    );
  }
}
