import 'package:flutter/material.dart';
import '../models/color_palette_model.dart';
import '../loaders/color_palette_loader.dart';

/// 🧩 Flutter ThemeExtension สำหรับส่งต่อ PaletteTokens (ชุดสีตามโหมด Light/Dark) ผ่าน ThemeData
class ColorPaletteExtension extends ThemeExtension<ColorPaletteExtension> {
  final PaletteTokens tokens;

  const ColorPaletteExtension(this.tokens);

  @override
  ThemeExtension<ColorPaletteExtension> copyWith({PaletteTokens? tokens}) {
    return ColorPaletteExtension(tokens ?? this.tokens);
  }

  @override
  ThemeExtension<ColorPaletteExtension> lerp(
    covariant ThemeExtension<ColorPaletteExtension>? other,
    double t,
  ) {
    if (other is! ColorPaletteExtension) return this;
    return t < 0.5 ? this : other;
  }
}

/// Fallback tokens
final PaletteTokens defaultFallbackTokens =
    ColorPaletteLoader.defaultFallbackPalette().light;
