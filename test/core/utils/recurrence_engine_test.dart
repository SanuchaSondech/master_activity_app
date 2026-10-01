import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/core/models/calendar_event_model.dart';
import 'package:master_activity_app/core/models/event_recurrence_rule.dart';
import 'package:master_activity_app/core/utils/recurrence_engine.dart';

void main() {
  group('RecurrenceEngine Tests', () {
    test('Daily recurrence generates occurrences every day within range', () {
      final startDate = DateTime(2026, 10, 1);
      final rule = const EventRecurrenceRule(
        frequency: RecurrenceFrequency.daily,
        endType: RecurrenceEndType.forever,
      );

      final dates = RecurrenceEngine.generateOccurrences(
        startDate: startDate,
        rule: rule,
        rangeStart: DateTime(2026, 10, 1),
        rangeEnd: DateTime(2026, 10, 5),
      );

      expect(dates.length, 5);
      expect(dates.map((d) => d.day).toList(), [1, 2, 3, 4, 5]);
    });

    test('Weekly recurrence generates occurrences on matching weekday', () {
      // 2026-10-02 is a Friday (weekday = 5)
      final startDate = DateTime(2026, 10, 2);
      final rule = const EventRecurrenceRule(
        frequency: RecurrenceFrequency.weekly,
        endType: RecurrenceEndType.forever,
      );

      final dates = RecurrenceEngine.generateOccurrences(
        startDate: startDate,
        rule: rule,
        rangeStart: DateTime(2026, 10, 1),
        rangeEnd: DateTime(2026, 10, 31),
      );

      // Fridays in Oct 2026: 2, 9, 16, 23, 30
      expect(dates.length, 5);
      expect(dates.map((d) => d.day).toList(), [2, 9, 16, 23, 30]);
    });

    test('Monthly recurrence clamps to last day of month correctly (31st day)', () {
      final startDate = DateTime(2026, 1, 31);
      final rule = const EventRecurrenceRule(
        frequency: RecurrenceFrequency.monthly,
        endType: RecurrenceEndType.forever,
      );

      // February 2026 has 28 days
      final febDates = RecurrenceEngine.generateOccurrences(
        startDate: startDate,
        rule: rule,
        rangeStart: DateTime(2026, 2, 1),
        rangeEnd: DateTime(2026, 2, 28),
      );

      expect(febDates.length, 1);
      expect(febDates.first.day, 28);

      // April 2026 has 30 days
      final aprDates = RecurrenceEngine.generateOccurrences(
        startDate: startDate,
        rule: rule,
        rangeStart: DateTime(2026, 4, 1),
        rangeEnd: DateTime(2026, 4, 30),
      );

      expect(aprDates.length, 1);
      expect(aprDates.first.day, 30);
    });

    test('Yearly recurrence handles leap day (Feb 29 to Feb 28 on non-leap years)', () {
      final startDate = DateTime(2024, 2, 29); // 2024 is leap year
      final rule = const EventRecurrenceRule(
        frequency: RecurrenceFrequency.yearly,
        endType: RecurrenceEndType.forever,
      );

      // In 2025 (non-leap), clamped to 28
      final dates2025 = RecurrenceEngine.generateOccurrences(
        startDate: startDate,
        rule: rule,
        rangeStart: DateTime(2025, 1, 1),
        rangeEnd: DateTime(2025, 12, 31),
      );

      expect(dates2025.length, 1);
      expect(dates2025.first.year, 2025);
      expect(dates2025.first.month, 2);
      expect(dates2025.first.day, 28);
    });

    test('Count end type limits total occurrences', () {
      final startDate = DateTime(2026, 10, 1);
      final rule = const EventRecurrenceRule(
        frequency: RecurrenceFrequency.daily,
        endType: RecurrenceEndType.count,
        count: 3,
      );

      final dates = RecurrenceEngine.generateOccurrences(
        startDate: startDate,
        rule: rule,
        rangeStart: DateTime(2026, 10, 1),
        rangeEnd: DateTime(2026, 10, 10),
      );

      expect(dates.length, 3);
      expect(dates.map((d) => d.day).toList(), [1, 2, 3]);
    });

    test('UntilDate end type limits occurrences before or on untilDate', () {
      final startDate = DateTime(2026, 10, 1);
      final rule = EventRecurrenceRule(
        frequency: RecurrenceFrequency.daily,
        endType: RecurrenceEndType.untilDate,
        untilDate: DateTime(2026, 10, 4),
      );

      final dates = RecurrenceEngine.generateOccurrences(
        startDate: startDate,
        rule: rule,
        rangeStart: DateTime(2026, 10, 1),
        rangeEnd: DateTime(2026, 10, 10),
      );

      expect(dates.length, 4);
      expect(dates.map((d) => d.day).toList(), [1, 2, 3, 4]);
    });

    test('createVirtualOccurrence creates deterministic synthetic ID and references master', () {
      final master = CalendarEvent(
        id: 'master-uuid-1234',
        calendarId: 'cal-1',
        calendarName: 'My Calendar',
        title: 'Weekly Standup',
        color: const Color(0xFFE07A5F),
        date: DateTime(2026, 10, 2),
      );


      final targetDate = DateTime(2026, 10, 9);
      final virtualOcc = RecurrenceEngine.createVirtualOccurrence(
        master,
        targetDate,
        isCompleted: true,
      );

      expect(virtualOcc.id, 'master-uuid-1234#2026-10-09');
      expect(virtualOcc.masterEventId, 'master-uuid-1234');
      expect(virtualOcc.actualMasterId, 'master-uuid-1234');
      expect(virtualOcc.isVirtualOccurrence, true);
      expect(virtualOcc.isCompleted, true);
      expect(virtualOcc.date, targetDate);
    });
  });
}
