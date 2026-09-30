import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/color_palette_model.dart';
import '../models/theme_skin_model.dart';
import 'surface_decorator.dart';

/// 🪟 พื้นผิวกระจกฝ้า (Glassmorphism Surface)
/// โดดเด่นด้วย BackdropFilter Blur, พื้นผิวโปร่งแสง, ขอบแสงสะท้อน และเงาลอยแบบนุ่มลึก
class GlassmorphismSurface extends SurfaceDecorator {
  const GlassmorphismSurface();

  @override
  BoxDecoration buildDecoration({
    required BuildContext context,
    required ThemeSkinModel skin,
    required PaletteTokens palette,
    required BorderRadius radius,
    required bool isDark,
    Color? customBackgroundColor,
  }) {
    final opacity = skin.surfaceConfig.surfaceOpacity.clamp(0.1, 0.95);
    final bgColor = (customBackgroundColor ?? palette.surface).withValues(alpha: opacity);

    return BoxDecoration(
      color: bgColor,
      borderRadius: radius,
      border: Border.all(
        color: palette.border.withValues(alpha: isDark ? 0.35 : 0.6),
        width: skin.surfaceConfig.borderWidth,
      ),
      boxShadow: [
        BoxShadow(
          color: palette.woodDark.withValues(alpha: isDark ? 0.3 : 0.08),
          blurRadius: 16,
          offset: const Offset(0, 4),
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
    final shouldBlur = enableBackdropBlur && skin.surfaceConfig.blurSigma > 0;
    if (!shouldBlur) return child;

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: skin.surfaceConfig.blurSigma,
          sigmaY: skin.surfaceConfig.blurSigma,
        ),
        child: child,
      ),
    );
  }
}
