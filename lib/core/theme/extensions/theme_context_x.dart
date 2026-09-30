import 'package:flutter/material.dart';
import '../models/color_palette_model.dart';
import '../models/theme_skin_model.dart';
import 'color_palette_extension.dart';
import 'theme_skin_extension.dart';

/// 🌟 BuildContext Extension สำหรับดึง Theme Skin และ Color Palette แบบ Reactive 120 FPS
extension ThemeContextX on BuildContext {
  /// 🐱 สกินด้านภาพ (มาสคอต, ไอคอน, สไตล์พื้นผิว, SVG paths)
  ThemeSkinModel get themeSkin =>
      Theme.of(this).extension<ThemeSkinExtension>()?.skin ??
      ThemeSkinModel.defaultCat();

  /// 🎨 ชุดสีปัจจุบันตามโหมด Light/Dark (Tokens ทั้งหมดในแอป ปราศจาก Hardcoded Colors)
  PaletteTokens get palette =>
      Theme.of(this).extension<ColorPaletteExtension>()?.tokens ??
      defaultFallbackTokens;

  /// 🔄 Alias ชี้ตรงไปยัง [palette] เพื่อความเข้ากันได้ย้อนหลัง 100% กับโค้ดเดิม
  PaletteTokens get colors => palette;
}
