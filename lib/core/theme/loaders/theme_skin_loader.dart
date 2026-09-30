import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/theme_skin_model.dart';

/// 📂 ตัวโหลดข้อมูล Theme Skin (Mascot & Textures) จาก JSON ใน assets/themes/
class ThemeSkinLoader {
  /// สแกน AssetManifest แล้วโหลดทุก .json ใน assets/themes/
  static Future<List<ThemeSkinModel>> loadAll() async {
    final skins = <ThemeSkinModel>[];

    try {
      final manifestRaw = await rootBundle.loadString('AssetManifest.json');
      final manifestMap = json.decode(manifestRaw) as Map<String, dynamic>;
      final skinPaths = manifestMap.keys
          .where((k) => k.startsWith('assets/themes/') && k.endsWith('.json'))
          .toList();

      for (final path in skinPaths) {
        try {
          final skin = await loadFromAsset(path);
          skins.add(skin);
        } catch (_) {
          // ข้ามไฟล์ที่เสีย
        }
      }
    } catch (_) {
      // หากยังไม่ได้ build manifest ให้ลองโหลดค่าเริ่มต้นโดยตรง
      try {
        final cat = await loadFromAsset('assets/themes/cat.json');
        skins.add(cat);
      } catch (_) {}
    }

    if (skins.isEmpty) {
      skins.add(ThemeSkinModel.defaultCat());
    }

    return skins;
  }

  /// โหลดสกินจาก asset path
  static Future<ThemeSkinModel> loadFromAsset(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    final map = json.decode(raw) as Map<String, dynamic>;
    return ThemeSkinModel.fromMap(map);
  }
}
