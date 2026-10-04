import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/core/models/calendar_event_model.dart';
import 'package:master_activity_app/core/models/calendar_shelf_item_model.dart';
import 'package:master_activity_app/core/models/calendar_style.dart';
import 'package:master_activity_app/core/models/focus_canvas_element_model.dart';
import 'package:master_activity_app/core/widgets/event_modal/event_detail_card_content.dart';
import 'package:master_activity_app/features/calendar/domain/repositories/calendar_repository.dart';
import 'package:master_activity_app/features/calendar/presentation/providers/shelf_providers.dart';

class MockCalendarRepository implements CalendarRepository {
  final Map<String, List<CalendarEvent>> _events = {};
  List<CalendarShelfItem> shelfItems = [
    const CalendarShelfItem(
      id: 'cal-a',
      title: 'ปฏิทิน A 📅',
      headerColor: Color(0xFFE07A5F),
      style: CalendarStyle.basic1,
    ),
    const CalendarShelfItem(
      id: 'cal-b',
      title: 'ปฏิทิน B 📖',
      headerColor: Color(0xFF81B29A),
      style: CalendarStyle.basic2,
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
  Future<void> updateEvent(CalendarEvent event) async {
    final key = _dateKey(event.date);
    final list = _events[key];
    if (list != null) {
      final idx = list.indexWhere((e) => e.id == event.id);
      if (idx != -1) {
        list[idx] = event;
      }
    }
  }

  @override
  Future<void> deleteEvent(CalendarEvent event) async {
    for (final list in _events.values) {
      list.removeWhere((e) => e.id == event.id);
    }
  }

  @override
  Future<List<CalendarShelfItem>> getShelfCalendars() async => shelfItems;

  @override
  Future<void> addShelfCalendar(CalendarShelfItem item) async => shelfItems.add(item);

  @override
  Future<void> updateShelfCalendar(String calendarId, CalendarShelfItem item) async {}

  @override
  Future<void> deleteShelfCalendar(String calendarId) async {
    shelfItems.removeWhere((item) => item.id == calendarId);
    // Purge events linked to this calendar
    for (final list in _events.values) {
      list.removeWhere((e) => e.calendarId == calendarId);
    }
  }

  @override
  Future<void> reorderShelfCalendars(List<String> orderedCalendarIds) async {}

  @override
  Future<void> toggleEventCompletion(CalendarEvent event, DateTime targetDate, bool isCompleted) async {}

  @override
  Future<void> loadEventsForMonth(DateTime month) async {}

  @override
  void clearAllCache() {
    _events.clear();
  }

  @override
  Future<List<FocusCanvasElement>> getFocusElements(DateTime date) async => [];

  @override
  Future<void> saveFocusElements(DateTime date, List<FocusCanvasElement> elements) async {}

  @override
  Future<void> deleteFocusElement(String elementId) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Calendar Bugfixes Regression Tests', () {
    // 1. ทดสอบ: สามารถเปลี่ยนหมวดหมู่ปฏิทินในการแก้ไขรายการ todolist ได้
    testWidgets('1. EventEditForm and EventDetailCardContent can change calendar category on edit', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final initialEvent = CalendarEvent(
        id: 'todo-1',
        title: 'อ่านหนังสือเตรียมสอบ',
        date: DateTime(2026, 10, 4),
        calendarId: 'cal-a',
        calendarName: 'ปฏิทิน A 📅',
        color: const Color(0xFFE07A5F),
      );

      final availableCalendars = [
        const CalendarShelfItem(
          id: 'cal-a',
          title: 'ปฏิทิน A 📅',
          headerColor: Color(0xFFE07A5F),
          style: CalendarStyle.basic1,
        ),
        const CalendarShelfItem(
          id: 'cal-b',
          title: 'ปฏิทิน B 📖',
          headerColor: Color(0xFF81B29A),
          style: CalendarStyle.basic2,
        ),
      ];

      CalendarEvent? updatedEvent;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EventDetailCardContent(
              event: initialEvent,
              availableCalendars: availableCalendars,
              initialIsEditing: true, // เข้าสู่โหมดแก้ไขทันที
              onToggleComplete: (_) {},
              onUpdateEvent: (updated) {
                updatedEvent = updated;
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // ตรวจสอบว่ามีชื่อปฏิทิน B ให้เลือก
      final bookBOption = find.text('ปฏิทิน B');
      expect(bookBOption, findsOneWidget);

      // แตะเลือกปฏิทิน B
      await tester.tap(bookBOption);
      await tester.pumpAndSettle();

      // แตะบันทึก
      final saveBtn = find.text('บันทึกกิจกรรม');
      expect(saveBtn, findsOneWidget);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      // ตรวจสอบว่า calendarId และ calendarName ถูกเปลี่ยนเป็น cal-b สำเร็จ
      expect(updatedEvent, isNotNull);
      expect(updatedEvent!.calendarId, equals('cal-b'));
      expect(updatedEvent!.calendarName, contains('ปฏิทิน B'));
      expect(updatedEvent!.color, equals(const Color(0xFF81B29A)));
    });

    // 2. ทดสอบ: เมื่อเปลี่ยนหมวดหมู่ปฏิทินเป็น B ปฏิทิน B จะถูกเปิดใช้งานอัตโนมัติ ไม่หายไปจากหน้าจอ
    test('2. activeShelfCalendarTitlesProvider activates calendar B when creating or updating event', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // ค่าเริ่มต้น: เลือกเฉพาะ 'cal-a'
      container.read(activeShelfCalendarTitlesProvider.notifier).setTitles({'cal-a'});
      expect(container.read(activeShelfCalendarTitlesProvider), equals({'cal-a'}));

      // เมื่อสร้างหรือแก้ไขกิจกรรมไปที่ 'cal-b'
      container.read(activeShelfCalendarTitlesProvider.notifier).activateCalendar('cal-b');

      // ตรวจสอบว่าทั้ง 'cal-a' และ 'cal-b' ถูกเลือกอยู่บนหิ้ง เพื่อให้ Todolist ของปฏิทิน B ปรากฏทันที
      final active = container.read(activeShelfCalendarTitlesProvider);
      expect(active.contains('cal-a'), isTrue);
      expect(active.contains('cal-b'), isTrue);
    });

    // 3. ทดสอบ: ลบเล่มปฏิทินแล้ว ข้อมูลและกิจกรรมในเล่มถูกล้างทั้งหมด ไม่ปรากฏซ้ำอีก
    test('3. Deleting calendar removes it and purges its events from repository', () async {
      final repo = MockCalendarRepository();

      final eventA = CalendarEvent(
        id: 'event-1',
        title: 'งานในปฏิทิน A',
        date: DateTime(2026, 10, 4),
        calendarId: 'cal-a',
        calendarName: 'ปฏิทิน A 📅',
        color: const Color(0xFFE07A5F),
      );
      final eventB = CalendarEvent(
        id: 'event-2',
        title: 'งานในปฏิทิน B',
        date: DateTime(2026, 10, 4),
        calendarId: 'cal-b',
        calendarName: 'ปฏิทิน B 📖',
        color: const Color(0xFF81B29A),
      );

      await repo.addEvent(eventA);
      await repo.addEvent(eventB);

      // ตรวจสอบว่ามี 2 กิจกรรม
      final initialEvents = await repo.getEventsForDate(DateTime(2026, 10, 4));
      expect(initialEvents.length, equals(2));

      // ลบปฏิทิน B
      await repo.deleteShelfCalendar('cal-b');

      // ตรวจสอบว่าเล่ม B หายไปจาก shelf
      final shelves = await repo.getShelfCalendars();
      expect(shelves.any((s) => s.id == 'cal-b'), isFalse);

      // ตรวจสอบว่ากิจกรรมในปฏิทิน B ถูกล้างออก ไม่หลงเหลือ
      final remainingEvents = await repo.getEventsForDate(DateTime(2026, 10, 4));
      expect(remainingEvents.length, equals(1));
      expect(remainingEvents.first.calendarId, equals('cal-a'));
    });
  });
}
