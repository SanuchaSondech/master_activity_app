import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/core/theme/theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Theme & Palette Models and Loaders Tests', () {
    test('Default Fallback Palette has complete semantic color tokens', () {
      final palette = ColorPaletteLoader.defaultFallbackPalette();
      expect(palette.key, 'cozy-classic');
      expect(palette.name, contains('Cozy Classic'));
      expect(palette.isUnlocked, isTrue);

      final light = palette.light;
      final dark = palette.dark;

      expect(light.primary, isNotNull);
      expect(light.surface, isNotNull);
      expect(light.textPrimary, isNotNull);
      expect(light.accent, isNotNull);
      expect(light.danger, isNotNull);

      expect(dark.primary, isNotNull);
      expect(dark.surface, isNotNull);
      expect(dark.textPrimary, isNotNull);
      expect(dark.accent, isNotNull);
      expect(dark.danger, isNotNull);
    });

    test('ColorPaletteModel parses JSON Map with fallback safety', () {
      final map = {
        'key': 'custom-teal',
        'name': 'Custom Teal',
        'unlockType': 'free',
        'isUnlocked': true,
        'previewColors': ['#0077B6', '#90E0EF'],
        'light': {
          'primary': '#0077B6',
          'background': '#FFFFFF',
          'surface': '#CAF0F8',
        },
        'dark': {
          'primary': '#90E0EF',
          'background': '#03045E',
          'surface': '#023E8A',
        },
      };

      final palette = ColorPaletteModel.fromMap(map);
      expect(palette.key, 'custom-teal');
      expect(palette.name, 'Custom Teal');
      expect(palette.light.primary, const Color(0xFF0077B6));
      expect(palette.dark.primary, const Color(0xFF90E0EF));
      expect(palette.previewColors.length, 2);
    });

    test('ThemeSkinModel parses JSON Map with fallback safety', () {
      final map = {
        'key': 'rabbit',
        'name': 'กระต่ายน้อย',
        'icon': 'assets/svg/icons/theme_rabbit.svg',
        'unlockType': 'locked',
        'isUnlocked': false,
        'surfaceStyle': 'glassmorphism',
        'surfaceConfig': {
          'blurSigma': 10.0,
          'surfaceOpacity': 0.8,
        },
      };

      final skin = ThemeSkinModel.fromMap(map);
      expect(skin.key, 'rabbit');
      expect(skin.name, 'กระต่ายน้อย');
      expect(skin.unlockType, UnlockType.locked);
      expect(skin.isUnlocked, isFalse);
      expect(skin.surfaceStyle, SurfaceStyleType.glassmorphism);
      expect(skin.surfaceConfig.blurSigma, 10.0);
    });
  });
}
