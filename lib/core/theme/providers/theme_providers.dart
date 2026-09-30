import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../base/app_theme_colors_extension.dart';
import '../extensions/color_palette_extension.dart';
import '../extensions/theme_skin_extension.dart';
import '../loaders/color_palette_loader.dart';
import '../loaders/theme_skin_loader.dart';
import '../models/color_palette_model.dart';
import '../models/theme_skin_model.dart';

// --- Shared Preferences Keys ---
const String _kPrefSkinKey = 'selected_skin_key';
const String _kPrefPaletteKey = 'selected_palette_key';
const String _kPrefThemeMode = 'selected_theme_mode';

/// 🐱 คลัง Theme Skins ทั้งหมดที่ค้นพบใน assets/themes/
final allThemeSkinsProvider = FutureProvider<List<ThemeSkinModel>>((ref) async {
  return ThemeSkinLoader.loadAll();
});

/// 🎨 คลัง Color Palettes ทั้งหมดที่ค้นพบใน assets/palettes/
final allColorPalettesProvider = FutureProvider<List<ColorPaletteModel>>((ref) async {
  return ColorPaletteLoader.loadAll();
});

/// 🐱 ผู้จัดการสกินที่ถูกเลือก (Selected Skin Key)
final selectedSkinKeyProvider =
    StateNotifierProvider<SelectedSkinKeyNotifier, String>((ref) {
  return SelectedSkinKeyNotifier();
});

class SelectedSkinKeyNotifier extends StateNotifier<String> {
  SelectedSkinKeyNotifier() : super('cat') {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_kPrefSkinKey);
      if (saved != null && saved.isNotEmpty) {
        state = saved;
      }
    } catch (_) {}
  }

  Future<void> setSkinKey(String key) async {
    state = key;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPrefSkinKey, key);
    } catch (_) {}
  }
}

/// 🎨 ผู้จัดการพาเลทสีที่ถูกเลือก (Selected Palette Key)
final selectedPaletteKeyProvider =
    StateNotifierProvider<SelectedPaletteKeyNotifier, String>((ref) {
  return SelectedPaletteKeyNotifier();
});

class SelectedPaletteKeyNotifier extends StateNotifier<String> {
  SelectedPaletteKeyNotifier() : super('cozy-classic') {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_kPrefPaletteKey);
      if (saved != null && saved.isNotEmpty) {
        state = saved;
      }
    } catch (_) {}
  }

  Future<void> setPaletteKey(String key) async {
    state = key;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPrefPaletteKey, key);
    } catch (_) {}
  }
}

/// 🌓 ผู้จัดการโหมดสว่าง/มืด (ThemeMode: Light / Dark / System)
final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system) {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final modeStr = prefs.getString(_kPrefThemeMode);
      if (modeStr == 'light') {
        state = ThemeMode.light;
      } else if (modeStr == 'dark') {
        state = ThemeMode.dark;
      } else if (modeStr == 'system') {
        state = ThemeMode.system;
      }
    } catch (_) {}
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPrefThemeMode, mode.name);
    } catch (_) {}
  }

  void toggleLightDark() {
    if (state == ThemeMode.dark) {
      setThemeMode(ThemeMode.light);
    } else {
      setThemeMode(ThemeMode.dark);
    }
  }
}

/// 🐱 Theme Skin ปัจจุบันที่กำลังใช้งาน
final activeThemeSkinProvider = Provider<ThemeSkinModel>((ref) {
  final skinKey = ref.watch(selectedSkinKeyProvider);
  final allSkinsAsync = ref.watch(allThemeSkinsProvider);

  return allSkinsAsync.maybeWhen(
    data: (skins) {
      final match = skins.where((s) => s.key == skinKey);
      return match.isNotEmpty ? match.first : ThemeSkinModel.defaultCat();
    },
    orElse: () => ThemeSkinModel.defaultCat(),
  );
});

/// 🎨 Color Palette ปัจจุบันที่กำลังใช้งาน
final activeColorPaletteProvider = Provider<ColorPaletteModel>((ref) {
  final paletteKey = ref.watch(selectedPaletteKeyProvider);
  final allPalettesAsync = ref.watch(allColorPalettesProvider);

  return allPalettesAsync.maybeWhen(
    data: (palettes) {
      final match = palettes.where((p) => p.key == paletteKey);
      return match.isNotEmpty
          ? match.first
          : ColorPaletteLoader.defaultFallbackPalette();
    },
    orElse: () => ColorPaletteLoader.defaultFallbackPalette(),
  );
});

/// 🛠️ ฟังก์ชันสร้าง ThemeData สำหรับ MaterialApp โดยรวมทั้ง Skin และ Palette เข้าด้วยกัน
ThemeData createThemedData({
  required ThemeSkinModel skin,
  required ColorPaletteModel palette,
  required bool isDark,
}) {
  final tokens = palette.getTokens(isDark: isDark);

  return ThemeData(
    useMaterial3: true,
    brightness: isDark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: tokens.background,
    colorScheme: isDark
        ? ColorScheme.dark(
            primary: tokens.primary,
            secondary: tokens.secondary,
            surface: tokens.surface,
            error: tokens.error,
            onPrimary: tokens.buttonPrimaryText,
            onSurface: tokens.textPrimary,
          )
        : ColorScheme.light(
            primary: tokens.primary,
            secondary: tokens.secondary,
            surface: tokens.surface,
            error: tokens.error,
            onPrimary: tokens.buttonPrimaryText,
            onSurface: tokens.textPrimary,
          ),
    appBarTheme: AppBarTheme(
      backgroundColor: tokens.background,
      foregroundColor: tokens.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
    ),
    dividerColor: tokens.divider,
    extensions: [
      ThemeSkinExtension(skin),
      ColorPaletteExtension(tokens),
      AppThemeColorsExtension(tokens),
    ],
  );
}
