import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/core/theme/base/app_theme_colors.dart';
import 'package:master_activity_app/core/theme/base/app_theme_colors_extension.dart';
import 'package:master_activity_app/core/theme/json/json_theme_loader.dart';
import 'package:master_activity_app/core/theme/theme_registry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 4: ThemeRegistry & Dynamic Theme System Tests', () {
    test('ThemeRegistry contains all 5 required preset themes', () {
      final registry = ThemeRegistry();
      expect(registry.getBundle('cozy-classic'), isNotNull);
      expect(registry.getBundle('matcha-cafe'), isNotNull);
      expect(registry.getBundle('sakura-dream'), isNotNull);
      expect(registry.getBundle('twilight-castle'), isNotNull);
      expect(registry.getBundle('dark-wood'), isNotNull);

      expect(registry.allBundles.length, greaterThanOrEqualTo(5));
    });

    test('Each preset theme adheres strictly to AppThemeColors contract', () {
      final registry = ThemeRegistry();
      for (final bundle in registry.allBundles) {
        final light = bundle.light;
        final dark = bundle.dark;

        expect(light, isA<AppThemeColors>());
        expect(dark, isA<AppThemeColors>());

        // Check essential semantic tokens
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

        // Check cat mascot tokens
        expect(bundle.cat.fur, isNotNull);
        expect(bundle.cat.stripe, isNotNull);
        expect(bundle.cat.eye, isNotNull);
      }
    });

    test('AppThemeBundle produces ThemeData with AppThemeColorsExtension attached', () {
      final registry = ThemeRegistry();
      final bundle = registry.getBundle('cozy-classic');

      final lightTheme = bundle.toThemeData(isDark: false);
      final lightExt = lightTheme.extension<AppThemeColorsExtension>();
      expect(lightExt, isNotNull);
      expect(lightExt!.colors.primary, bundle.light.primary);

      final darkTheme = bundle.toThemeData(isDark: true);
      final darkExt = darkTheme.extension<AppThemeColorsExtension>();
      expect(darkExt, isNotNull);
      expect(darkExt!.colors.primary, bundle.dark.primary);
    });

    test('JsonThemeLoader can parse valid theme JSON correctly', () {
      const jsonContent = '''
      {
        "id": "custom-ocean",
        "name": "Custom Ocean",
        "light": {
          "primary": "#0077B6",
          "secondary": "#90E0EF",
          "surface": "#CAF0F8",
          "background": "#FFFFFF",
          "textPrimary": "#03045E",
          "textSecondary": "#0077B6",
          "textDisabled": "#90E0EF",
          "border": "#0096C7",
          "divider": "#ADE8F4",
          "accent": "#00B4D8",
          "danger": "#D62828",
          "buttonPrimary": "#0077B6",
          "buttonPrimaryText": "#FFFFFF",
          "buttonSecondary": "#CAF0F8",
          "buttonDanger": "#D62828",
          "mascot": {
            "fur": "#90E0EF",
            "stripe": "#0077B6",
            "innerEar": "#FFB703",
            "nose": "#FB8500",
            "eye": "#03045E",
            "blush": "#FFB703"
          }
        },
        "dark": {
          "primary": "#90E0EF",
          "secondary": "#0077B6",
          "surface": "#023E8A",
          "background": "#03045E",
          "textPrimary": "#CAF0F8",
          "textSecondary": "#90E0EF",
          "textDisabled": "#0077B6",
          "border": "#0096C7",
          "divider": "#023E8A",
          "accent": "#48CAE4",
          "danger": "#EF233C",
          "buttonPrimary": "#90E0EF",
          "buttonPrimaryText": "#03045E",
          "buttonSecondary": "#0077B6",
          "buttonDanger": "#EF233C",
          "mascot": {
            "fur": "#0077B6",
            "stripe": "#90E0EF",
            "innerEar": "#FFB703",
            "nose": "#FB8500",
            "eye": "#CAF0F8",
            "blush": "#FFB703"
          }
        }
      }
      ''';

      final bundle = JsonThemeLoader.loadFromString(jsonContent);
      expect(bundle, isNotNull);
      expect(bundle.key, 'custom');
      expect(bundle.name, 'Custom Ocean');
      expect(bundle.light.primary, const Color(0xFF0077B6));
      expect(bundle.dark.primary, const Color(0xFF90E0EF));
    });
  });
}
