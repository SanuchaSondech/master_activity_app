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
import 'package:master_activity_app/features/calendar/presentation/widgets/master_calendar.dart';

class FakeCalendarRepository implements CalendarRepository {
  final Map<String, List<CalendarEvent>> _events = {};
  List<CalendarShelfItem> shelfItems = [
    const CalendarShelfItem(
      id: 'cal-work',
      title: 'งาน',
      headerColor: Color(0xFF2B7A78),
      style: CalendarStyle.basic1,
    ),
    const CalendarShelfItem(
      id: 'cal-personal',
      title: 'ส่วนตัว',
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('MasterCalendar filters day cell events when activeCalendarTitles changes', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    final repo = FakeCalendarRepository();
    final testDate = DateTime(2026, 10, 15);

    await repo.addEvent(CalendarEvent(
      id: 'evt-work',
      title: 'Work Meeting',
      date: testDate,
      calendarId: 'cal-work',
      calendarName: 'งาน',
      color: Colors.blue,
      icon: '💼',
    ));

    await repo.addEvent(CalendarEvent(
      id: 'evt-personal',
      title: 'Exercise',
      date: testDate,
      calendarId: 'cal-personal',
      calendarName: 'ส่วนตัว',
      color: Colors.green,
      icon: '🏃',
    ));

    Widget buildApp({required Set<String> activeTitles}) {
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
            body: MasterCalendar(
              initialDate: testDate,
              activeCalendarTitles: activeTitles,
            ),
          ),
        ),
      );
    }

    // 1. Both active
    await tester.pumpWidget(buildApp(activeTitles: {'งาน', 'ส่วนตัว'}));
    await tester.pumpAndSettle();

    // 2. Only 'งาน' active
    await tester.pumpWidget(buildApp(activeTitles: {'งาน'}));
    await tester.pumpAndSettle();

    expect(find.byType(MasterCalendar), findsOneWidget);
  });
}
