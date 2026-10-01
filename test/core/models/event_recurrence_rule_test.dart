import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/core/models/event_recurrence_rule.dart';

void main() {
  group('EventRecurrenceRule Tests', () {
    test('Smart labels generate natural Thai text', () {
      final fridayDate = DateTime(2026, 10, 2); // Friday

      final weekly = const EventRecurrenceRule(frequency: RecurrenceFrequency.weekly);
      expect(weekly.getSmartLabel(fridayDate), 'ทุกวันศุกร์');

      final monthly = const EventRecurrenceRule(frequency: RecurrenceFrequency.monthly);
      expect(monthly.getSmartLabel(fridayDate), 'ทุกวันที่ 2');

      final yearly = const EventRecurrenceRule(frequency: RecurrenceFrequency.yearly);
      expect(yearly.getSmartLabel(fridayDate), 'ทุก 2 ต.ค.');

      final daily = const EventRecurrenceRule(frequency: RecurrenceFrequency.daily);
      expect(daily.getSmartLabel(fridayDate), 'ทุกวัน');

      final none = const EventRecurrenceRule(frequency: RecurrenceFrequency.none);
      expect(none.getSmartLabel(fridayDate), 'ไม่ทำซ้ำ');
    });

    test('Collapsed summary badge formats end conditions properly', () {
      final baseDate = DateTime(2026, 10, 2);

      final forever = const EventRecurrenceRule(
        frequency: RecurrenceFrequency.weekly,
        endType: RecurrenceEndType.forever,
      );
      expect(forever.getCollapsedSummary(baseDate), 'ทุกวันศุกร์ (ตลอดไป)');

      final count = const EventRecurrenceRule(
        frequency: RecurrenceFrequency.weekly,
        endType: RecurrenceEndType.count,
        count: 5,
      );
      expect(count.getCollapsedSummary(baseDate), 'ทุกวันศุกร์ (5 ครั้ง)');

      final until = EventRecurrenceRule(
        frequency: RecurrenceFrequency.weekly,
        endType: RecurrenceEndType.untilDate,
        untilDate: DateTime(2026, 12, 31),
      );
      // 2026 + 543 = 2569 -> '69'
      expect(until.getCollapsedSummary(baseDate), 'ทุกวันศุกร์ (ถึง 31 ธ.ค. 69)');
    });

    test('Serialization toMap and fromMap works seamlessly', () {
      final countRule = const EventRecurrenceRule(
        frequency: RecurrenceFrequency.daily,
        endType: RecurrenceEndType.count,
        count: 12,
      );

      final countMap = countRule.toMap();
      expect(countMap['recurrence_type'], 'daily');
      expect(countMap['recurrence_end_type'], 'count');
      expect(countMap['recurrence_count'], 12);
      expect(countMap['recurrence_until'], isNull);

      final deserializedCount = EventRecurrenceRule.fromMap(countMap);
      expect(deserializedCount.frequency, RecurrenceFrequency.daily);
      expect(deserializedCount.endType, RecurrenceEndType.count);
      expect(deserializedCount.count, 12);

      final untilRule = EventRecurrenceRule(
        frequency: RecurrenceFrequency.monthly,
        endType: RecurrenceEndType.untilDate,
        untilDate: DateTime(2027, 5, 1),
      );

      final untilMap = untilRule.toMap();
      expect(untilMap['recurrence_type'], 'monthly');
      expect(untilMap['recurrence_end_type'], 'until_date');
      expect(untilMap['recurrence_until'], '2027-05-01');

      final deserializedUntil = EventRecurrenceRule.fromMap(untilMap);
      expect(deserializedUntil.frequency, RecurrenceFrequency.monthly);
      expect(deserializedUntil.endType, RecurrenceEndType.untilDate);
      expect(deserializedUntil.untilDate?.year, 2027);
      expect(deserializedUntil.untilDate?.month, 5);
      expect(deserializedUntil.untilDate?.day, 1);
    });

  });
}
