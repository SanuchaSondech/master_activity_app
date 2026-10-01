import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/core/theme/theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('2-Axis Theme & Palette Architecture Tests', () {
    test('Default Cat ThemeSkinModel has complete valid assets and cozy surface style', () {
      final defaultSkin = ThemeSkinModel.defaultCat();
      expect(defaultSkin.key, 'cat');
      expect(defaultSkin.name, 'แมวเหมียว');
      expect(defaultSkin.unlockType, UnlockType.free);
      expect(defaultSkin.isUnlocked, isTrue);
      expect(defaultSkin.surfaceStyle, SurfaceStyleType.cozyStorybook);

      // Verify mascot asset paths
      expect(defaultSkin.mascot.icon, contains('theme_cat.svg'));
      expect(defaultSkin.mascot.appBarSleeping, contains('sleeping_cat.svg'));
      expect(defaultSkin.mascot.shelfSleeping, contains('long_sleeping_cat.svg'));

      // Verify texture asset paths
      expect(defaultSkin.textures.shelfWood, contains('wood.svg'));
      expect(defaultSkin.textures.woodGrain, contains('wood_grain.svg'));
      expect(defaultSkin.textures.ivyBranch, contains('ivy_branch.svg'));
    });

    test('SurfaceStyleType and UnlockType safe string parsing fallbacks', () {
      expect(SurfaceStyleType.fromString('cozyStorybook'), SurfaceStyleType.cozyStorybook);
      expect(SurfaceStyleType.fromString('glassmorphism'), SurfaceStyleType.glassmorphism);
      expect(SurfaceStyleType.fromString('neumorphism'), SurfaceStyleType.neumorphism);
      expect(SurfaceStyleType.fromString('unknown_style'), SurfaceStyleType.cozyStorybook);
      expect(SurfaceStyleType.fromString(null), SurfaceStyleType.cozyStorybook);

      expect(UnlockType.fromString('free'), UnlockType.free);
      expect(UnlockType.fromString('locked'), UnlockType.locked);
      expect(UnlockType.fromString('achievement'), UnlockType.achievement);
      expect(UnlockType.fromString('anything_else'), UnlockType.free);
      expect(UnlockType.fromString(null), UnlockType.free);
    });

    test('SurfaceDecorator factory resolves correct surface decorator strategies', () {
      final cozyDecorator = SurfaceDecorator.forStyle(SurfaceStyleType.cozyStorybook);
      expect(cozyDecorator, isA<CozyStorybookSurface>());

      final glassDecorator = SurfaceDecorator.forStyle(SurfaceStyleType.glassmorphism);
      expect(glassDecorator, isA<GlassmorphismSurface>());

      final neuDecorator = SurfaceDecorator.forStyle(SurfaceStyleType.neumorphism);
      expect(neuDecorator, isA<NeumorphismSurface>());
    });

    test('ColorPaletteModel generates consistent ThemeData for Light and Dark modes', () {
      final skin = ThemeSkinModel.defaultCat();
      final palette = ColorPaletteLoader.defaultFallbackPalette();

      final lightTheme = createThemedData(skin: skin, palette: palette, isDark: false);
      expect(lightTheme.brightness, Brightness.light);
      expect(lightTheme.scaffoldBackgroundColor, palette.light.background);
      expect(lightTheme.colorScheme.primary, palette.light.primary);
      expect(lightTheme.extension<ColorPaletteExtension>()?.tokens, palette.light);
      expect(lightTheme.extension<ThemeSkinExtension>()?.skin, skin);

      final darkTheme = createThemedData(skin: skin, palette: palette, isDark: true);
      expect(darkTheme.brightness, Brightness.dark);
      expect(darkTheme.scaffoldBackgroundColor, palette.dark.background);
      expect(darkTheme.colorScheme.primary, palette.dark.primary);
      expect(darkTheme.extension<ColorPaletteExtension>()?.tokens, palette.dark);
    });
  });
}
