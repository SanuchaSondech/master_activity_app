import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/core/theme/castle_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('Theme Inheritance & Dynamic Global System Tests', () {
    test('All theme presets strictly inherit from AppAtmosphereTheme', () {
      expect(CastleAtmosphereTheme.terracotta, isA<AppAtmosphereTheme>());
      expect(CastleAtmosphereTheme.sage, isA<AppAtmosphereTheme>());
      expect(CastleAtmosphereTheme.skyBlue, isA<AppAtmosphereTheme>());
    });

    test('Each theme subclass provides complete mandatory variables', () {
      for (final theme in CastleAtmosphereTheme.presets) {
        expect(theme.key.isNotEmpty, isTrue);
        expect(theme.name.isNotEmpty, isTrue);
        expect(theme.primary, isNotNull);
        expect(theme.dark, isNotNull);
        expect(theme.canvas, isNotNull);
        expect(theme.background, isNotNull);
        expect(theme.accent, isNotNull);

        // Cat Mascot tokens
        expect(theme.catBreed.isNotEmpty, isTrue);
        expect(theme.catFur, isNotNull);
        expect(theme.catStripe, isNotNull);
        expect(theme.catInnerEar, isNotNull);
        expect(theme.catNose, isNotNull);
        expect(theme.catEye, isNotNull);
        expect(theme.catBlush, isNotNull);
      }
    });

    test('Theme lookup by key resolves correctly', () {
      final skyBlue = CastleAtmosphereTheme.fromKey('sky-blue');
      expect(skyBlue, isA<SkyBlueAtmosphereTheme>());
      expect(skyBlue.key, 'sky-blue');
      expect(skyBlue.name, 'Morning Sky Blue');

      final terracotta = CastleAtmosphereTheme.fromKey('terracotta');
      expect(terracotta, isA<TerracottaAtmosphereTheme>());

      final sage = CastleAtmosphereTheme.fromKey('sage');
      expect(sage, isA<SageAtmosphereTheme>());
    });

    test('Each theme generates consistent app-wide ThemeData', () {
      for (final theme in CastleAtmosphereTheme.presets) {
        final lightTheme = theme.toThemeData(isDark: false);
        expect(lightTheme.colorScheme.primary, theme.primary);
        expect(lightTheme.scaffoldBackgroundColor, theme.bgLight);

        final darkTheme = theme.toThemeData(isDark: true);
        expect(darkTheme.colorScheme.primary, theme.primary);
        expect(darkTheme.scaffoldBackgroundColor, theme.bgDark);
      }
    });

    test('Dynamic lerp between themes creates a valid DynamicAtmosphereTheme', () {
      final lerped = CastleAtmosphereTheme.lerp(
        CastleAtmosphereTheme.terracotta,
        CastleAtmosphereTheme.skyBlue,
        0.5,
      );

      expect(lerped, isA<AppAtmosphereTheme>());
      expect(lerped.primary, isNotNull);
      expect(lerped.catEye, isNotNull);
    });
  });
}
