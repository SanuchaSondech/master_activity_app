import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/core/models/holiday_model.dart';

void main() {
  group('Holiday Model Tests', () {
    test('fromJson parses API payload with types array correctly', () {
      final json = {
        'date': '2026-04-13',
        'localName': 'วันสงกรานต์',
        'name': 'Songkran Festival',
        'countryCode': 'TH',
        'types': ['Public'],
      };

      final holiday = Holiday.fromJson(json);
      expect(holiday.isOfficial, isTrue);
      expect(holiday.localName, 'วันสงกรานต์');
    });

    test('toJson and fromJson preserve isOfficial during cache roundtrip', () {
      final original = Holiday(
        date: DateTime(2026, 4, 13),
        localName: 'วันสงกรานต์',
        name: 'Songkran Festival',
        countryCode: 'TH',
        isOfficial: true,
      );

      final json = original.toJson();
      expect(json['isOfficial'], isTrue);

      final restored = Holiday.fromJson(json);
      expect(restored.isOfficial, isTrue);
      expect(restored.localName, original.localName);
    });
  });
}
