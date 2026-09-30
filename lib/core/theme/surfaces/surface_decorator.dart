import 'package:flutter/material.dart';
import '../models/color_palette_model.dart';
import '../models/surface_style_type.dart';
import '../models/theme_skin_model.dart';
import 'cozy_storybook_surface.dart';
import 'glassmorphism_surface.dart';
import 'neumorphism_surface.dart';

/// 📜 Interface กลางของสไตล์พื้นผิว (Surface Decorator Contract)
abstract class SurfaceDecorator {
  const SurfaceDecorator();

  static const SurfaceDecorator _cozy = CozyStorybookSurface();
  static const SurfaceDecorator _glass = GlassmorphismSurface();
  static const SurfaceDecorator _neu = NeumorphismSurface();

  /// Resolver คืนอินสแตนซ์ Decorator ตามประเภทสไตล์
  static SurfaceDecorator forStyle(SurfaceStyleType style) {
    return switch (style) {
      SurfaceStyleType.glassmorphism => _glass,
      SurfaceStyleType.neumorphism => _neu,
      SurfaceStyleType.cozyStorybook || SurfaceStyleType.flatMinimal => _cozy,
    };
  }

  /// สร้าง BoxDecoration สำหรับพื้นผิวตามชุดสีและสกิน
  BoxDecoration buildDecoration({
    required BuildContext context,
    required ThemeSkinModel skin,
    required PaletteTokens palette,
    required BorderRadius radius,
    required bool isDark,
    Color? customBackgroundColor,
  });

  /// ห่อหุ้ม Widget ภายในด้วยเอฟเฟกต์เฉพาะตัว (เช่น BackdropFilter)
  Widget buildSurfaceWrapper({
    required BuildContext context,
    required Widget child,
    required ThemeSkinModel skin,
    required PaletteTokens palette,
    required BorderRadius radius,
    required bool isDark,
    required bool enableBackdropBlur,
  });
}
