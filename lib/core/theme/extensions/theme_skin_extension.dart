import 'package:flutter/material.dart';
import '../models/theme_skin_model.dart';

/// 🧩 Flutter ThemeExtension สำหรับส่งต่อ ThemeSkinModel ผ่าน ThemeData
class ThemeSkinExtension extends ThemeExtension<ThemeSkinExtension> {
  final ThemeSkinModel skin;

  const ThemeSkinExtension(this.skin);

  @override
  ThemeExtension<ThemeSkinExtension> copyWith({ThemeSkinModel? skin}) {
    return ThemeSkinExtension(skin ?? this.skin);
  }

  @override
  ThemeExtension<ThemeSkinExtension> lerp(
    covariant ThemeExtension<ThemeSkinExtension>? other,
    double t,
  ) {
    if (other is! ThemeSkinExtension) return this;
    return t < 0.5 ? this : other;
  }
}
