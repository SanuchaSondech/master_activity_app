import 'package:flutter/material.dart';

/// 🎨 ฟังก์ชันช่วยเหลือแปลงสี Hex <-> Color
class ColorUtils {
  /// แปลง Hex String เช่น '#E07A5F', '#FFE07A5F', 'E07A5F' เป็น [Color]
  static Color parse(String? hexString, {Color fallback = const Color(0xFF3D405B)}) =>
      fromHex(hexString, fallback: fallback);

  static Color fromHex(String? hexString, {Color fallback = const Color(0xFF3D405B)}) {
    if (hexString == null || hexString.trim().isEmpty) {
      return fallback;
    }

    var cleanHex = hexString.replaceAll('#', '').trim();
    if (cleanHex.length == 6) {
      cleanHex = 'FF$cleanHex';
    }

    if (cleanHex.length != 8) {
      return fallback;
    }

    final val = int.tryParse(cleanHex, radix: 16);
    if (val == null) return fallback;
    return Color(val);
  }

  /// แปลง [Color] เป็น Hex String ในรูปแบบ '#RRGGBB' หรือ '#AARRGGBB'
  static String toHex(Color color, {bool includeAlpha = false}) {
    if (includeAlpha) {
      return '#${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';
    }
    return '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }
}
