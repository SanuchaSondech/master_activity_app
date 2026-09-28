import 'dart:convert';
import 'package:flutter/services.dart';
import '../app_theme_bundle.dart';
import '../base/cat_mascot_tokens.dart';
import 'json_theme_colors.dart';

/// 📂 ตัวโหลดธีมจากไฟล์ JSON ใน assets/themes/
class JsonThemeLoader {
  /// สแกน AssetManifest แล้วโหลดทุก .json ใน assets/themes/
  static Future<List<AppThemeBundle>> loadAll() async {
    try {
      final manifestRaw = await rootBundle.loadString('AssetManifest.json');
      final manifestMap = json.decode(manifestRaw) as Map<String, dynamic>;
      final themePaths = manifestMap.keys
          .where((k) => k.startsWith('assets/themes/') && k.endsWith('.json'))
          .toList();

      final bundles = <AppThemeBundle>[];
      for (final path in themePaths) {
        try {
          final bundle = await loadFromAsset(path);
          bundles.add(bundle);
        } catch (_) {
          // ข้ามไฟล์ที่ไม่ถูกต้อง
        }
      }
      return bundles;
    } catch (_) {
      // กรณี AssetManifest ยังไม่ได้ build หรือไม่มีไฟล์
      return [];
    }
  }

  /// โหลดธีมเดี่ยวจาก JSON String
  static AppThemeBundle loadFromString(String jsonString) {
    final map = json.decode(jsonString) as Map<String, dynamic>;
    return loadFromMap(map);
  }

  /// โหลดธีมจาก asset path
  static Future<AppThemeBundle> loadFromAsset(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    return loadFromString(raw);
  }

  /// โหลดธีมจาก Map
  static AppThemeBundle loadFromMap(Map<String, dynamic> map) {
    final lightMap = (map['light'] as Map<String, dynamic>?) ?? {};
    final darkMap = (map['dark'] as Map<String, dynamic>?) ?? {};
    final catMap = (map['cat'] as Map<String, dynamic>?) ?? {};

    return AppThemeBundle(
      key: map['key'] as String? ?? 'custom',
      name: map['name'] as String? ?? 'Custom Theme',
      light: JsonThemeColors.fromMap(lightMap),
      dark: JsonThemeColors.fromMap(darkMap),
      cat: CatMascotTokens.fromMap(catMap),
    );
  }
}
