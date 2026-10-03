import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/core/models/calendar_event_model.dart';
import 'package:master_activity_app/core/models/calendar_shelf_item_model.dart';
import 'package:master_activity_app/core/models/calendar_style.dart';
import 'package:master_activity_app/core/models/focus_canvas_element_model.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import 'package:master_activity_app/features/calendar/domain/repositories/calendar_repository.dart';
import 'package:master_activity_app/features/calendar/presentation/providers/calendar_providers.dart';
import 'package:master_activity_app/features/calendar/presentation/widgets/calendar_details_section.dart';

class FakeCalendarRepository implements CalendarRepository {
  final Map<String, List<CalendarEvent>> _events = {};
  List<CalendarShelfItem> shelfItems = [
    const CalendarShelfItem(
      id: 'cal-default',
      title: 'ปฏิทินทั่วไป 📅',
      headerColor: Color(0xFFE07A5F),
      style: CalendarStyle.basic1,
    ),
  ];

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  Future<List<CalendarEvent>> getEventsForDate(DateTime date) async {
    return _events[_dateKey(date)] ?? [];
  }

  @override
  List<CalendarEvent> getEventsForDateSync(DateTime date) {
    return _events[_dateKey(date)] ?? [];
  }

  @override
  Future<void> addEvent(CalendarEvent event) async {
    final key = _dateKey(event.date);
    _events.putIfAbsent(key, () => []).add(event);
  }

  @override
  Future<List<CalendarShelfItem>> getShelfCalendars() async => shelfItems;

  @override
  Future<void> addShelfCalendar(CalendarShelfItem item) async => shelfItems.add(item);

  @override
  Future<void> updateShelfCalendar(String calendarId, CalendarShelfItem item) async {}

  @override
  Future<void> deleteShelfCalendar(String calendarId) async {}

  @override
  Future<void> reorderShelfCalendars(List<String> orderedCalendarIds) async {}

  @override
  Future<void> deleteEvent(CalendarEvent event) async {}

  @override
  Future<void> updateEvent(CalendarEvent event) async {}

  @override
  Future<void> loadEventsForMonth(DateTime month) async {}

  @override
  Future<void> toggleEventCompletion(CalendarEvent event, DateTime targetDate, bool isCompleted) async {}

  @override
  void clearAllCache() => _events.clear();

  @override
  Future<void> deleteFocusElement(String elementId) async {}

  @override
  Future<List<FocusCanvasElement>> getFocusElements(DateTime date) async => [];

  @override
  Future<void> saveFocusElements(DateTime date, List<FocusCanvasElement> elements) async {}
}

Widget buildTestWidget({
  required Widget child,
  required FakeCalendarRepository repo,
}) {
  return ProviderScope(
    overrides: [
      calendarRepositoryProvider.overrideWithValue(repo),
    ],
    child: MaterialApp(
      theme: ThemeData(
        extensions: [
          AppThemeColorsExtension(defaultFallbackTokens),
        ],
      ),
      home: Scaffold(
        body: child,
      ),
    ),
  );
}

void main() {
  group('CalendarDetailsSection Display & Filter Tests', () {
    testWidgets('shows newly added event when activeCalendarTitles contains matching title with emoji variation', (tester) async {
      final fakeRepo = FakeCalendarRepository();
      final targetDate = DateTime(2026, 10, 2);

      // สร้างกิจกรรมใหม่โดยชื่อ calendarName ตัด emoji ออก ("ปฏิทินทั่วไป")
      final event = CalendarEvent(
        id: 'evt-1',
        calendarId: 'cal-default',
        calendarName: 'ปฏิทินทั่วไป',
        title: 'อ่านหนังสือเตรียมสอบ',
        date: targetDate,
        color: const Color(0xFFE07A5F),
      );
      await fakeRepo.addEvent(event);

      await tester.pumpWidget(
        buildTestWidget(
          repo: fakeRepo,
          child: CalendarDetailsSection(
            selectedDate: targetDate,
            activeCalendarTitles: const {'ปฏิทินทั่วไป 📅'},
          ),
        ),
      );

      await tester.pumpAndSettle();

      // ตรวจสอบว่ากิจกรรมแสดงผล ไม่ตกไปอยู่ในหน้าว่าง (Empty State)
      expect(find.text('อ่านหนังสือเตรียมสอบ'), findsOneWidget);
      expect(find.text('ยังไม่มีกิจกรรมในวันนี้'), findsNothing);
    });

    testWidgets('shows event when calendarId matches active shelf calendar even if calendarName differs', (tester) async {
      final fakeRepo = FakeCalendarRepository();
      final targetDate = DateTime(2026, 10, 2);

      // เล่มปฏิทินบนหิ้ง id='cal-default', title='งานโปรเจกต์ 💼'
      fakeRepo.shelfItems = [
        const CalendarShelfItem(
          id: 'cal-default',
          title: 'งานโปรเจกต์ 💼',
          headerColor: Color(0xFFE07A5F),
          style: CalendarStyle.basic1,
        ),
      ];

      // กิจกรรมมี calendarId='cal-default' แต่ calendarName อาจเป็นสตริงเก่า
      final event = CalendarEvent(
        id: 'evt-2',
        calendarId: 'cal-default',
        calendarName: 'โปรเจกต์',
        title: 'ส่งสรุปผลประจำสัปดาห์',
        date: targetDate,
        color: const Color(0xFFE07A5F),
      );
      await fakeRepo.addEvent(event);

      await tester.pumpWidget(
        buildTestWidget(
          repo: fakeRepo,
          child: CalendarDetailsSection(
            selectedDate: targetDate,
            activeCalendarTitles: const {'งานโปรเจกต์ 💼'},
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('ส่งสรุปผลประจำสัปดาห์'), findsOneWidget);
      expect(find.text('ยังไม่มีกิจกรรมในวันนี้'), findsNothing);
    });
  });
}
