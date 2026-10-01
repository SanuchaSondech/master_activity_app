import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/theme_skin_model.dart';

/// 📂 ตัวโหลดข้อมูล Theme Skin (Mascot & Textures) จาก JSON ใน assets/themes/
class ThemeSkinLoader {
  /// ⚠️ รายการสกิน 3 ตัวละครตามโปรโตไทป์ (Cat, Hamster, Dog)
  /// ปัจจุบันแอปสร้างเสร็จ 3 หน้า จึงเปิดใช้งานธีมแมว ('cat') เป็นหลัก
  /// ส่วนแฮมสเตอร์และหมาเป็นสกินพรีวิวที่ติดสถานะล็อกตามโปรโตไทป์
  static const List<String> themeAssetPaths = [
    'assets/themes/cat.json',
    'assets/themes/hamster.json',
    'assets/themes/dog.json',
  ];

  /// โหลดธีมสกินทั้งหมดในระบบ (เรียงลำดับ Cat -> Hamster -> Dog)
  static Future<List<ThemeSkinModel>> loadAll() async {
    final skins = <ThemeSkinModel>[];

    for (final path in themeAssetPaths) {
      try {
        final skin = await loadFromAsset(path);
        skins.add(skin);
      } catch (_) {
        // หากโหลด asset ไม่ได้ (เช่น ใน isolated test) ให้ข้ามไป
      }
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
