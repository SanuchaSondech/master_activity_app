import 'package:flutter/material.dart';
import '../models/color_palette_model.dart';
import '../models/theme_skin_model.dart';
import 'surface_decorator.dart';

/// ⚪ พื้นผิวนูนต่ำ (Neumorphism Surface)
/// โดดเด่นด้วยเงาคู่ 2 ทิศทาง (Top-left Highlight + Bottom-right Depth Shadow) ไร้ขอบตัด
class NeumorphismSurface extends SurfaceDecorator {
  const NeumorphismSurface();

  @override
  BoxDecoration buildDecoration({
    required BuildContext context,
    required ThemeSkinModel skin,
    required PaletteTokens palette,
    required BorderRadius radius,
    required bool isDark,
    Color? customBackgroundColor,
  }) {
    final highlightColor = isDark
        ? palette.surfaceVariant.withValues(alpha: 0.5)
        : palette.wallPaper.withValues(alpha: 0.9);
    final depthColor = palette.woodDark.withValues(alpha: isDark ? 0.4 : 0.12);
    final depth = skin.surfaceConfig.elevationDepth.clamp(2.0, 10.0);

    return BoxDecoration(
      color: customBackgroundColor ?? palette.surface,
      borderRadius: radius,
      boxShadow: [
        BoxShadow(
          color: highlightColor,
          offset: Offset(-depth, -depth),
          blurRadius: depth * 2,
        ),
        BoxShadow(
          color: depthColor,
          offset: Offset(depth, depth),
          blurRadius: depth * 2,
        ),
      ],
    );
  }

  @override
  Widget buildSurfaceWrapper({
    required BuildContext context,
    required Widget child,
    required ThemeSkinModel skin,
    required PaletteTokens palette,
    required BorderRadius radius,
    required bool isDark,
    required bool enableBackdropBlur,
  }) {
    // โหมด Neumorphism ไม่ใช้ BackdropFilter
    return child;
  }
}
