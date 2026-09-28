import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/app/routes.dart';
import 'package:master_activity_app/core/models/calendar_event_model.dart';
import 'package:master_activity_app/core/models/calendar_shelf_item_model.dart';
import 'package:master_activity_app/core/models/calendar_style.dart';
import 'package:master_activity_app/core/models/focus_canvas_element_model.dart';
import 'package:master_activity_app/core/services/holiday_service.dart';
import 'package:master_activity_app/features/calendar/domain/repositories/calendar_repository.dart';
import 'package:master_activity_app/features/calendar/presentation/providers/calendar_providers.dart';

class MockCalendarRepository implements CalendarRepository {
  List<CalendarShelfItem> shelfItems = [
    const CalendarShelfItem(
      id: 'cal-1',
      title: 'ปฏิทินแรก 📅',
      headerColor: Color(0xFFE07A5F),
      style: CalendarStyle.basic1,
    ),
  ];
  bool throwOnAdd = false;

  @override
  Future<List<CalendarShelfItem>> getShelfCalendars() async => shelfItems;

  @override
  Future<void> addShelfCalendar(CalendarShelfItem item) async {
    if (throwOnAdd) {
      throw Exception('Simulated network error');
    }
    shelfItems.add(item);
  }

  @override
  Future<void> updateShelfCalendar(String calendarId, CalendarShelfItem item) async {}

  @override
  Future<void> deleteShelfCalendar(String calendarId) async {}

  @override
  Future<void> reorderShelfCalendars(List<String> orderedCalendarIds) async {}

  @override
  Future<void> deleteShelfCalendarByIndex(int index, {String? calendarId}) async {}

  @override
  Future<void> reorderShelfCalendarsByIndex(int oldIndex, int newIndex) async {}

  @override
  Future<void> updateShelfCalendarByIndex(int index, CalendarShelfItem item, {String? calendarId}) async {}

  @override
  Future<void> addEvent(CalendarEvent event) async {}

  @override
  Future<void> deleteEvent(CalendarEvent event) async {}

  @override
  Future<void> updateEvent(CalendarEvent event) async {}

  @override
  Future<List<CalendarEvent>> getEventsForDate(DateTime date) async => [];

  @override
  List<CalendarEvent> getEventsForDateSync(DateTime date) => [];

  @override
  Future<void> deleteFocusElement(String elementId) async {}

  @override
  Future<List<FocusCanvasElement>> getFocusElements(DateTime date) async => [];

  @override
  Future<void> saveFocusElements(DateTime date, List<FocusCanvasElement> elements) async {}
}

void main() {
  group('Phase 3: State Management & Architecture Hardening Tests', () {
    test('holidayServiceProvider provides HolidayService instance', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final service = container.read(holidayServiceProvider);
      expect(service, isNotNull);
      expect(identical(service, HolidayService.instance), isTrue);
    });

    test('Modular barrel export calendar_providers.dart provides all needed providers', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(eventStoreRevisionProvider), 0);
      expect(container.read(shelfRevisionProvider), 0);
      expect(container.read(networkInfoProvider), isNotNull);
    });

    test('ShelfCalendarsNotifier rolls back optimistic state on error', () async {
      final mockRepo = MockCalendarRepository();
      mockRepo.throwOnAdd = true;

      final container = ProviderContainer(
        overrides: [
          calendarRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      // โหลด state เริ่มต้น
      final initial = await container.read(shelfCalendarsProvider.future);
      expect(initial.length, 1);
      expect(initial.first.title, 'ปฏิทินแรก 📅');

      final newItem = const CalendarShelfItem(
        id: 'cal-2',
        title: 'ปฏิทินเล่มสอง 🌿',
        headerColor: Color(0xFF81B29A),
        style: CalendarStyle.basic2,
      );

      // เรียก addCalendar ซึ่งจะพ่น Exception และทำการ Rollback
      await expectLater(
        container.read(shelfCalendarsProvider.notifier).addCalendar(newItem),
        throwsA(isA<Exception>()),
      );

      // ตรวจสอบว่า state ถูก Rollback กลับมาเป็นของเดิม
      final afterRollback = container.read(shelfCalendarsProvider).value;
      expect(afterRollback, isNotNull);
      expect(afterRollback!.length, 1);
      expect(afterRollback.first.id, 'cal-1');
    });

    test('routerProvider creates GoRouter without throwing', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      expect(router, isNotNull);
      expect(router.configuration.routes.isNotEmpty, isTrue);
    });
  });
}
