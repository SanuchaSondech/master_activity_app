import 'package:flutter/material.dart';

abstract class ColorUtils {
  /// แปลงค่า String hex, int หรือ null ให้เป็น Color Object
  static Color parse(dynamic val, {Color fallback = const Color(0xFF3D405B)}) {
    if (val == null) return fallback;
    if (val is int) return Color(val);
    if (val is String) {
      String clean = val.replaceFirst('#', '').trim();
      if (clean.length == 6) clean = 'FF$clean';
      final int? parsed = int.tryParse(clean, radix: 16);
      if (parsed != null) return Color(parsed);
    }
    return fallback;
  }

  /// แปลง Color เป็น hex string รูปแบบ '#RRGGBB' หรือ '#AARRGGBB'
  static String toHex(Color color, {bool includeAlpha = true}) {
    final argb = color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
    return includeAlpha ? '#$argb' : '#${argb.substring(2)}';
  }
}
