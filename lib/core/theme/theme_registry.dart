import 'package:flutter/material.dart';
import 'app_theme_bundle.dart';
import 'base/cat_mascot_tokens.dart';
import 'builtin/basic_dark_colors.dart';
import 'builtin/basic_light_colors.dart';
import 'builtin/preset_theme_colors.dart';
import 'json/json_theme_loader.dart';

/// 🏛️ คลังเก็บและจัดการธีมทั้งหมดในแอปพลิเคชัน (Theme Registry)
/// รองรับทั้งธีมพื้นฐาน 5 สไตล์ (Cozy Classic, Matcha Cafe, Sakura Dream, Twilight Castle, Dark Wood)
/// และโหลดเพิ่มเติมจาก JSON Assets ได้โดยอัตโนมัติ
class ThemeRegistry {
  final Map<String, AppThemeBundle> _bundles = {};

  ThemeRegistry() {
    _registerBuiltins();
  }

  void _registerBuiltins() {
    // 1. Cozy Classic (Terracotta Tabby)
    register(
      const AppThemeBundle(
        key: 'cozy-classic',
        name: '🌅 Cozy Classic',
        light: BasicLightColors(),
        dark: BasicDarkColors(),
        cat: CatMascotTokens(
          breed: 'Ginger Tabby (แมวส้ม)',
          fur: Color(0xFFF7A55C),
          stripe: Color(0xFFD6732B),
          innerEar: Color(0xFFFFC5B8),
          nose: Color(0xFFE27357),
          eye: Color(0xFF382922),
          blush: Color(0x59FFA07A),
        ),
      ),
    );

    // 2. Matcha Cafe (Silver Meadow Tabby)
    register(
      const AppThemeBundle(
        key: 'matcha-cafe',
        name: '🌿 Matcha Cafe',
        light: MatchaCafeLightColors(),
        dark: MatchaCafeDarkColors(),
        cat: CatMascotTokens(
          breed: 'Silver Meadow Tabby (แมวหมอกครีมเงิน)',
          fur: Color(0xFFEAE5DE),
          stripe: Color(0xFF6E8E7D),
          innerEar: Color(0xFFFFD1DC),
          nose: Color(0xFFDE7C88),
          eye: Color(0xFF2A3D32),
          blush: Color(0x59FFAEC9),
        ),
      ),
    );

    // 3. Sakura Dream (Scottish Fold)
    register(
      const AppThemeBundle(
        key: 'sakura-dream',
        name: '🌸 Sakura Dream',
        light: SakuraDreamLightColors(),
        dark: SakuraDreamDarkColors(),
        cat: CatMascotTokens(
          breed: 'Scottish Fold (แมวสก็อตซากุระ)',
          fur: Color(0xFFFECDD3),
          stripe: Color(0xFFF472B6),
          innerEar: Color(0xFFFFF1F2),
          nose: Color(0xFFFB7185),
          eye: Color(0xFF3D1520),
          blush: Color(0x59FCA5C1),
        ),
      ),
    );

    // 4. Twilight Castle (Blue Point Siamese)
    register(
      const AppThemeBundle(
        key: 'twilight-castle',
        name: '🌌 Twilight Castle',
        light: TwilightCastleLightColors(),
        dark: TwilightCastleDarkColors(),
        cat: CatMascotTokens(
          breed: 'Blue Point Siamese (แมววิเชียรมาศแต้มฟ้า)',
          fur: Color(0xFFFAF9F6),
          stripe: Color(0xFF5D7B9A),
          innerEar: Color(0xFFFFD6E0),
          nose: Color(0xFFE58B98),
          eye: Color(0xFF1D65B2),
          blush: Color(0x59FFB6C1),
        ),
      ),
    );

    // 5. Dark Wood (British Shorthair Brown)
    register(
      const AppThemeBundle(
        key: 'dark-wood',
        name: '🪵 Dark Wood',
        light: DarkWoodLightColors(),
        dark: DarkWoodDarkColors(),
        cat: CatMascotTokens(
          breed: 'British Shorthair (แมวช็อกโกแลต)',
          fur: Color(0xFFD4A373),
          stripe: Color(0xFF8A5B38),
          innerEar: Color(0xFFFFD8CC),
          nose: Color(0xFF9E5B3F),
          eye: Color(0xFF5A3921),
          blush: Color(0x59FFAB91),
        ),
      ),
    );
  }

  /// ลงทะเบียน Bundle
  void register(AppThemeBundle bundle) {
    _bundles[bundle.key] = bundle;
  }

  /// โหลดธีม JSON ทั้งหมดจาก Assets
  Future<void> loadJsonThemes() async {
    final jsonBundles = await JsonThemeLoader.loadAll();
    for (final bundle in jsonBundles) {
      register(bundle);
    }
  }

  /// รายชื่อชุดธีมทั้งหมด
  List<AppThemeBundle> get allBundles => _bundles.values.toList();

  /// ดึง Theme Bundle ตาม key (รองรับ aliases เก่า เช่น 'terracotta', 'sage', 'sky-blue')
  AppThemeBundle getBundle(String key) {
    // Check aliases
    final normalizedKey = switch (key) {
      'terracotta' => 'cozy-classic',
      'sage' => 'matcha-cafe',
      'sky-blue' || 'skyBlue' => 'twilight-castle',
      'sakura' => 'sakura-dream',
      _ => key,
    };

    return _bundles[normalizedKey] ??
        _bundles['cozy-classic'] ??
        _bundles.values.first;
  }
}
