import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/core/widgets/event_modal/cozy_date_time_bar.dart';

void main() {
  group('CozyDateTimeBar Tests', () {
    testWidgets('calculates duration correctly and renders duration text (e.g. 7 ชม. 20 นาที)', (tester) async {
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
            ),
          ),
        ),
      );

      // Verify duration calculated: 09:00 to 16:20 is 7 hours 20 minutes
      expect(find.text('7 ชม. 20 นาที'), findsOneWidget);
      expect(find.text('24 ชม.'), findsNothing);
    });

    testWidgets('renders single hour duration correctly (e.g. 2 ชม.)', (tester) async {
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
              endTime: const TimeOfDay(hour: 11, minute: 0),
              onEndTimeChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('2 ชม.'), findsOneWidget);
    });

    testWidgets('hides time picker row when isAllDay is true', (tester) async {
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
            ),
          ),
        ),
      );

      expect(find.text('7 ชม. 20 นาที'), findsNothing);
      expect(find.byType(Switch), findsOneWidget);
    });
  });
}
