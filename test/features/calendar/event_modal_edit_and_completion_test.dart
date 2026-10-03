import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/core/models/calendar_event_model.dart';
import 'package:master_activity_app/core/models/event_recurrence_rule.dart';
import 'package:master_activity_app/core/widgets/event_modal/event_edit_form.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Event Modal Edit & Recurrence Tests', () {
    testWidgets('EventEditForm allows selecting calendar book when defaultIcon is null without TypeError', (tester) async {
      final sampleEvent = CalendarEvent(
        id: 'test-event-1',
        title: 'Original Title',
        date: DateTime(2026, 10, 13),
        calendarId: 'cal-1',
        calendarName: 'ปฏิทินเดิม',
        color: const Color(0xFFE07A5F),
        recurrenceRule: const EventRecurrenceRule(frequency: RecurrenceFrequency.daily),
      );

      final books = [
        {
          'id': 'cal-1',
          'title': 'ปฏิทินเดิม',
          'color': const Color(0xFFE07A5F),
          'defaultIcon': null,
        },
        {
          'id': 'cal-2',
          'title': 'งานสำคัญ',
          'color': const Color(0xFF81B29A),
          'defaultIcon': null, // Specifically test null defaultIcon
        },
      ];

      CalendarEvent? savedEvent;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EventEditForm(
              event: sampleEvent,
              calendarBooks: books,
              initialBookIndex: 0,
              onSave: (updated) => savedEvent = updated,
              onCancel: () {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find second book and tap it
      final secondBook = find.text('งานสำคัญ');
      expect(secondBook, findsOneWidget);

      await tester.tap(secondBook);
      await tester.pumpAndSettle();

      // Tap save
      final saveBtn = find.text('บันทึกกิจกรรม');
      expect(saveBtn, findsOneWidget);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(savedEvent, isNotNull);
      expect(savedEvent!.calendarId, equals('cal-2'));
      expect(savedEvent!.calendarName, equals('งานสำคัญ'));
      expect(savedEvent!.color, equals(const Color(0xFF81B29A)));
    });
  });
}
