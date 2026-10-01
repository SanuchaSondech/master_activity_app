import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/color_palette_model.dart';

/// 📂 ตัวโหลดชุดสี Color Palette จาก JSON ใน assets/palettes/
class ColorPaletteLoader {
  /// ⚠️ รายการพาเลทสี 4 โทนตามโปรโตไทป์
  /// 1. Cozy Classic (ฟรี/ปลดล็อก - โทนหลักที่ใช้ทั่วทั้งแอป)
  /// 2. Frosty Ocean (ล็อก - พรีวิวน้ำเงิน)
  /// 3. Sweet Lavender (ล็อก - พรีวิวชมพูม่วง)
  /// 4. Matcha Cafe (ล็อก - พรีวิวเขียวมัทฉะ)
  /// หมายเหตุ: ปัจจุบันแอปเพิ่งสร้างเสร็จ 3 หน้า (จาก 5 หน้า) สีในแอปจึงยังยึดกับ Cozy Classic เป็นหลัก
  static const List<String> paletteAssetPaths = [
    'assets/palettes/cozy_classic.json',
    'assets/palettes/frosty_ocean.json',
    'assets/palettes/sweet_lavender.json',
    'assets/palettes/matcha_cafe.json',
  ];

  /// โหลดพาเลทสีทั้งหมดในระบบตามลำดับที่กำหนดไว้
  static Future<List<ColorPaletteModel>> loadAll() async {
    final palettes = <ColorPaletteModel>[];

    for (final path in paletteAssetPaths) {
      try {
        final palette = await loadFromAsset(path);
        palettes.add(palette);
      } catch (_) {
        // หากโหลด asset ไม่ได้ (เช่น ใน isolated test) ให้ข้ามไป
      }
    }

    if (palettes.isEmpty) {
      palettes.add(defaultFallbackPalette());
    }

    return palettes;
  }

  /// โหลดพาเลทจาก asset path
  static Future<ColorPaletteModel> loadFromAsset(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    final map = json.decode(raw) as Map<String, dynamic>;
    return ColorPaletteModel.fromMap(map);
  }

  /// พาเลทตั้งต้นกรณีฉุกเฉิน (Safe Emergency Fallback)
  static ColorPaletteModel defaultFallbackPalette() {
    return ColorPaletteModel.fromMap(const {
      'key': 'cozy-classic',
      'name': '🌅 Cozy Classic',
      'isUnlocked': true,
      'previewColors': ['#FFFDF7', '#FAF6EE', '#E07A5F', '#81B29A', '#4A3E37'],
    });
  }
}
