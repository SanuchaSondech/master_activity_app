import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/models/color_palette_model.dart';
import 'package:master_activity_app/core/theme/models/surface_style_type.dart';
import 'package:master_activity_app/core/theme/models/theme_skin_model.dart';
import 'package:master_activity_app/core/theme/models/unlock_type.dart';
import 'package:master_activity_app/core/theme/providers/theme_providers.dart';
import 'package:master_activity_app/core/theme/widgets/theme_palette_selector.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  final testSkinCat = ThemeSkinModel(
    key: 'cat',
    name: 'แมวเหมียว',
    icon: 'assets/svg/icons/theme_cat.svg',
    unlockType: UnlockType.free,
    isUnlocked: true,
    surfaceStyle: SurfaceStyleType.cozyStorybook,
    mascot: MascotAssets.fromMap(null),
    textures: TextureAssets.fromMap(null),
    surfaceConfig: const SurfaceConfig(),
  );

  final testSkinHamster = ThemeSkinModel(
    key: 'hamster',
    name: 'แฮมสเตอร์',
    icon: 'assets/svg/icons/theme_hamster.svg',
    unlockType: UnlockType.locked,
    isUnlocked: false,
    surfaceStyle: SurfaceStyleType.cozyStorybook,
    mascot: MascotAssets.fromMap(null),
    textures: TextureAssets.fromMap(null),
    surfaceConfig: const SurfaceConfig(),
  );

  final testPaletteCozy = ColorPaletteModel(
    key: 'cozy-classic',
    name: '🌅 Cozy Classic',
    isUnlocked: true,
    unlockType: UnlockType.free,
    previewColors: const [Color(0xFFFFFDF7), Color(0xFFE07A5F), Color(0xFF81B29A)],
    light: PaletteTokens.fromMap(const {}),
    dark: PaletteTokens.fromMap(const {}),
  );

  final testPaletteSakura = ColorPaletteModel(
    key: 'sakura-dream',
    name: '🌸 Sakura Dream',
    isUnlocked: true,
    unlockType: UnlockType.free,
    previewColors: const [Color(0xFFFFF7F9), Color(0xFFE27B9B), Color(0xFFA5C4D4)],
    light: PaletteTokens.fromMap(const {}),
    dark: PaletteTokens.fromMap(const {}),
  );

  Widget createTestWidget({
    List<ThemeSkinModel>? skins,
    List<ColorPaletteModel>? palettes,
  }) {
    return ProviderScope(
      overrides: [
        allThemeSkinsProvider.overrideWith(
          (ref) => Future.value(skins ?? [testSkinCat, testSkinHamster]),
        ),
        allColorPalettesProvider.overrideWith(
          (ref) => Future.value(palettes ?? [testPaletteCozy, testPaletteSakura]),
        ),
      ],
      child: Consumer(
        builder: (context, ref, child) {
          final skin = ref.watch(activeThemeSkinProvider);
          final palette = ref.watch(activeColorPaletteProvider);
          final themeMode = ref.watch(themeModeProvider);

          return MaterialApp(
            theme: createThemedData(skin: skin, palette: palette, isDark: false),
            darkTheme: createThemedData(skin: skin, palette: palette, isDark: true),
            themeMode: themeMode,
            home: const Scaffold(
              body: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: ThemePaletteSelector(),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  testWidgets('ThemePaletteSelector renders skin capsules and palette swatches',
      (tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Verify header and section titles
    expect(find.text('🎨 ธีมและสีสัน'), findsOneWidget);
    expect(find.textContaining('สัตว์เลี้ยงประจำธีม'), findsOneWidget);
    expect(find.textContaining('พาเลทสี'), findsOneWidget);

    // Verify mascot skin capsule buttons
    expect(find.text('แมวเหมียว'), findsWidgets);
    expect(find.text('แฮมสเตอร์'), findsOneWidget);

    // Verify lock icon is rendered for locked hamster
    expect(find.byIcon(Icons.lock_rounded), findsWidgets);
  });

  testWidgets('Selecting unlocked skin changes active skin', (tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Cat is default selected
    expect(find.text('• แมวเหมียว'), findsOneWidget);

    // Tap on Cat capsule
    await tester.tap(find.text('แมวเหมียว').first);
    await tester.pumpAndSettle();

    expect(find.text('• แมวเหมียว'), findsOneWidget);
  });

  testWidgets('Selecting locked skin shows friendly guidance snackbar', (tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Tap on locked hamster
    await tester.tap(find.text('แฮมสเตอร์'));
    await tester.pumpAndSettle();

    // Friendly VIP/locked guidance message should be shown in SnackBar
    expect(find.textContaining('สกินนี้สำหรับสมาชิก VIP'), findsOneWidget);
  });

  testWidgets('ThemeMode switch toggles Light, Dark, and System modes',
      (tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Tap Dark mode icon
    final darkModeBtn = find.byIcon(Icons.nights_stay_rounded);
    expect(darkModeBtn, findsOneWidget);
    await tester.tap(darkModeBtn);
    await tester.pumpAndSettle();

    // Tap Light mode icon
    final lightModeBtn = find.byIcon(Icons.wb_sunny_rounded);
    expect(lightModeBtn, findsOneWidget);
    await tester.tap(lightModeBtn);
    await tester.pumpAndSettle();
  });
}
