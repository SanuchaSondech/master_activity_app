import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/core/models/event_recurrence_rule.dart';
import 'package:master_activity_app/core/widgets/event_modal/cozy_date_time_bar.dart';
import 'package:master_activity_app/core/widgets/event_modal/smart_recurrence_selector.dart';

void main() {
  group('CozyDateTimeBar Tests', () {
    testWidgets('renders SmartRecurrenceSelector in time row when isAllDay is false', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CozyDateTimeBar(
              date: DateTime(2026, 9, 28),
              onDateChanged: (_) {},
              isAllDay: false,
              onAllDayChanged: (_) {},
              startTime: const TimeOfDay(hour: 9, minute: 0),
              onStartTimeChanged: (_) {},
              endTime: const TimeOfDay(hour: 16, minute: 20),
              onEndTimeChanged: (_) {},
              recurrenceRule: EventRecurrenceRule.none(),
              onRecurrenceRuleChanged: (_) {},
            ),
          ),
        ),
      );

      // Verify duration text is removed and SmartRecurrenceSelector is rendered in place
      expect(find.text('7 ชม. 20 นาที'), findsNothing);
      expect(find.byType(SmartRecurrenceSelector), findsOneWidget);
      expect(find.text('ครั้งเดียว'), findsOneWidget);
    });

    testWidgets('renders recurring rule label correctly in time row', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CozyDateTimeBar(
              date: DateTime(2026, 10, 2), // Friday
              onDateChanged: (_) {},
              isAllDay: false,
              onAllDayChanged: (_) {},
              startTime: const TimeOfDay(hour: 9, minute: 0),
              onStartTimeChanged: (_) {},
              endTime: const TimeOfDay(hour: 11, minute: 0),
              onEndTimeChanged: (_) {},
              recurrenceRule: const EventRecurrenceRule(
                frequency: RecurrenceFrequency.weekly,
                endType: RecurrenceEndType.forever,
              ),
              onRecurrenceRuleChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('2 ชม.'), findsNothing);
      expect(find.text('ทุกสัปดาห์'), findsOneWidget);
      expect(find.text('ตลอดไป'), findsOneWidget);
    });

    testWidgets('moves SmartRecurrenceSelector to top row next to AllDay switch when isAllDay is true', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CozyDateTimeBar(
              date: DateTime(2026, 9, 28),
              onDateChanged: (_) {},
              isAllDay: true,
              onAllDayChanged: (_) {},
              startTime: const TimeOfDay(hour: 9, minute: 0),
              onStartTimeChanged: (_) {},
              endTime: const TimeOfDay(hour: 16, minute: 20),
              onEndTimeChanged: (_) {},
              recurrenceRule: EventRecurrenceRule.none(),
              onRecurrenceRuleChanged: (_) {},
            ),
          ),
        ),
      );

      // Time row is hidden, but recurrence selector remains available in top row
      expect(find.byType(SmartRecurrenceSelector), findsOneWidget);
      expect(find.text('ครั้งเดียว'), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);
    });
  });
}

