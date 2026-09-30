import 'package:flutter/material.dart';
import '../models/color_palette_model.dart';
import '../models/theme_skin_model.dart';
import 'surface_decorator.dart';

/// 🪵 พื้นผิวสไตล์นิทานอบอุ่น (Cozy Storybook Surface)
/// โดดเด่นด้วยขอบไม้ ผิวกระดาษอุ่น และเงานุ่มลอยเป็นธรรมชาติ (Zero Hardcoded Colors)
class CozyStorybookSurface extends SurfaceDecorator {
  const CozyStorybookSurface();

  @override
  BoxDecoration buildDecoration({
    required BuildContext context,
    required ThemeSkinModel skin,
    required PaletteTokens palette,
    required BorderRadius radius,
    required bool isDark,
    Color? customBackgroundColor,
  }) {
    return BoxDecoration(
      color: customBackgroundColor ?? palette.surface,
      borderRadius: radius,
      border: Border.all(
        color: palette.woodDark,
        width: skin.surfaceConfig.borderWidth,
      ),
      boxShadow: [
        BoxShadow(
          color: palette.woodDark.withValues(alpha: isDark ? 0.25 : 0.12),
          offset: const Offset(0, 3),
          blurRadius: 4,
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
    // โหมด Storybook ไม่ต้องใช้ BackdropFilter เพื่อรักษา 120 FPS
    return child;
  }
}
