import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme_bundle.dart';
import 'base/app_theme_colors.dart';
import 'theme_registry.dart';

export 'app_theme_bundle.dart';
export 'base/app_theme_colors.dart';
export 'base/app_theme_colors_extension.dart';
export 'theme_registry.dart';
export 'extensions/color_palette_extension.dart';
export 'extensions/theme_skin_extension.dart';
export 'extensions/theme_context_x.dart';
export 'models/color_palette_model.dart';
export 'models/surface_style_type.dart';
export 'models/theme_skin_model.dart';
export 'models/unlock_type.dart';
export 'providers/theme_providers.dart';
export 'widgets/theme_surface.dart';
export 'widgets/theme_palette_selector.dart';

// --- Shared Preferences Keys ---
const String _kPrefThemeKey = 'selected_theme_key';
const String _kPrefThemeMode = 'selected_theme_mode';

/// 🏛️ Theme Registry Provider (Single source of truth for all themes)
final themeRegistryProvider = Provider<ThemeRegistry>((ref) {
  final registry = ThemeRegistry();
  // Automatically trigger JSON loading in background
  registry.loadJsonThemes();
  return registry;
});

/// 🎨 Selected Theme Key Provider (e.g. 'cozy-classic', 'matcha-cafe', 'sakura-dream', etc.)
final selectedThemeKeyProvider =
    StateNotifierProvider<SelectedThemeNotifier, String>((ref) {
      return SelectedThemeNotifier();
    });

class SelectedThemeNotifier extends StateNotifier<String> {
  SelectedThemeNotifier() : super('cozy-classic') {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedKey = prefs.getString(_kPrefThemeKey);
      if (savedKey != null && savedKey.isNotEmpty) {
        state = savedKey;
      }
    } catch (_) {}
  }

  Future<void> setThemeKey(String key) async {
    state = key;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPrefThemeKey, key);
    } catch (_) {}
  }
}

/// 🌓 Theme Mode Provider (light, dark, system)
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((
  ref,
) {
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

/// 📦 Current AppThemeBundle Provider
final currentThemeBundleProvider = Provider<AppThemeBundle>((ref) {
  final registry = ref.watch(themeRegistryProvider);
  final key = ref.watch(selectedThemeKeyProvider);
  return registry.getBundle(key);
});

/// 🌟 appThemeColorsProvider: ให้ Widget ทั่วทั้งแอปดึงสีปัจจุบันไปใช้ (Reactive 100%)
final appThemeColorsProvider = Provider<AppThemeColors>((ref) {
  final bundle = ref.watch(currentThemeBundleProvider);
  final mode = ref.watch(themeModeProvider);

  // If system mode, fallback to light for pure provider unless context is provided
  if (mode == ThemeMode.dark) {
    return bundle.dark;
  }
  return bundle.light;
});
