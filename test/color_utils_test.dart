import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/core/utils/color_utils.dart';

void main() {
  group('ColorUtils Tests', () {
    test('ColorUtils.parse parses 6-digit hex string with #', () {
      final color = ColorUtils.parse('#E07A5F');
      expect(color, isNotNull);
      expect(color!.toARGB32(), 0xFFE07A5F);
    });

    test('ColorUtils.parse parses 8-digit hex string with #', () {
      final color = ColorUtils.parse('#80E07A5F');
      expect(color, isNotNull);
      expect(color!.toARGB32(), 0x80E07A5F);
    });

    test('ColorUtils.parse parses int value directly', () {
      final color = ColorUtils.parse(0xFF112233);
      expect(color, isNotNull);
      expect(color!.toARGB32(), 0xFF112233);
    });

    test('ColorUtils.parse returns fallback on null or invalid input', () {
      const fallback = Color(0xFFAABBCC);
      expect(ColorUtils.parse(null, fallback: fallback), fallback);
      expect(ColorUtils.parse('invalid-hex', fallback: fallback), fallback);
      expect(ColorUtils.parse(12.34, fallback: fallback), fallback);
    });

    test('ColorUtils.toHex formats with and without alpha correctly', () {
      const color = Color(0xFFE07A5F);
      expect(ColorUtils.toHex(color, includeAlpha: true), '#FFE07A5F');
      expect(ColorUtils.toHex(color, includeAlpha: false), '#E07A5F');
    });
  });
}
