import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/color_palette_model.dart';

/// 📂 ตัวโหลดชุดสี Color Palette จาก JSON ใน assets/palettes/
class ColorPaletteLoader {
  /// สแกน AssetManifest แล้วโหลดทุก .json ใน assets/palettes/
  static Future<List<ColorPaletteModel>> loadAll() async {
    final palettes = <ColorPaletteModel>[];

    try {
      final manifestRaw = await rootBundle.loadString('AssetManifest.json');
      final manifestMap = json.decode(manifestRaw) as Map<String, dynamic>;
      final palettePaths = manifestMap.keys
          .where((k) => k.startsWith('assets/palettes/') && k.endsWith('.json'))
          .toList();

      for (final path in palettePaths) {
        try {
          final palette = await loadFromAsset(path);
          palettes.add(palette);
        } catch (_) {
          // ข้ามไฟล์ที่เสีย
        }
      }
    } catch (_) {
      // โหลด fallback โดยตรง
      try {
        final classic = await loadFromAsset('assets/palettes/cozy_classic.json');
        palettes.add(classic);
      } catch (_) {}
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
