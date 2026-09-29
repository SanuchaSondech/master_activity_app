import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/core/models/calendar_shelf_item_model.dart';
import 'package:master_activity_app/core/models/calendar_style.dart';
import 'package:master_activity_app/core/theme/base/app_theme_colors_extension.dart';
import 'package:master_activity_app/core/theme/builtin/basic_light_colors.dart';
import 'package:master_activity_app/core/widgets/master_calendar/core_master_calendar.dart';
import 'package:master_activity_app/core/widgets/mini_calendar_on_shelf/shelf_sleeping_cat_cover.dart';
import 'package:master_activity_app/features/calendar/domain/repositories/shelf_repository.dart';
import 'package:master_activity_app/features/calendar/presentation/providers/shelf_providers.dart';

class MockShelfRepository implements ShelfRepository {
  List<CalendarShelfItem> items = [];

  @override
  Future<List<CalendarShelfItem>> getShelfCalendars() async => items;

  @override
  Future<void> addShelfCalendar(CalendarShelfItem item) async => items.add(item);

  @override
  Future<void> updateShelfCalendar(String calendarId, CalendarShelfItem item) async {
    final idx = items.indexWhere((c) => c.id == calendarId);
    if (idx != -1) items[idx] = item;
  }

  @override
  Future<void> deleteShelfCalendar(String calendarId) async {
    items.removeWhere((c) => c.id == calendarId);
  }

  @override
  Future<void> reorderShelfCalendars(List<String> orderedCalendarIds) async {
    final map = {for (final i in items) i.id: i};
    items = orderedCalendarIds.map((id) => map[id]!).toList();
  }
}

Widget buildTestWrapper({required Widget child, List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      theme: ThemeData(
        extensions: const [
          AppThemeColorsExtension(BasicLightColors()),
        ],
      ),
      home: Scaffold(
        body: Center(
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  group('Task 1: Shelf Calendar Reorder & Update Tests', () {
    test('updateCalendar after reorder updates correct item by ID without duplication', () async {
      final mockRepo = MockShelfRepository();
      final itemA = const CalendarShelfItem(
        id: 'cal_a',
        style: CalendarStyle.basic1,
        title: 'ปฏิทิน A',
        orderIndex: 0,
      );
      final itemB = const CalendarShelfItem(
        id: 'cal_b',
        style: CalendarStyle.basic2,
        title: 'ปฏิทิน B',
        orderIndex: 1,
      );
      mockRepo.items = [itemA, itemB];

      final container = ProviderContainer(
        overrides: [
          shelfRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(shelfCalendarsProvider.notifier);
      await container.read(shelfCalendarsProvider.future);

      // สลับตำแหน่ง: cal_a (index 0) ไป index 1 -> รายการกลายเป็น [cal_b, cal_a]
      await notifier.reorderCalendars(0, 1);
      var currentList = container.read(shelfCalendarsProvider).value!;
      expect(currentList[0].id, 'cal_b');
      expect(currentList[1].id, 'cal_a');

      // อัปเดตข้อมูล cal_a โดยส่ง index เดิม (0) แต่ระบุ calendarId: 'cal_a'
      final updatedA = itemA.copyWith(title: 'ปฏิทิน A แก้ไขแล้ว');
      await notifier.updateCalendar(0, updatedA, calendarId: 'cal_a');

      currentList = container.read(shelfCalendarsProvider).value!;
      // ต้องไม่เกิดการทับซ้อนหรือกลายเป็น cal_a ทั้งสองตำแหน่ง
      expect(currentList.length, 2);
      expect(currentList[0].id, 'cal_b');
      expect(currentList[0].title, 'ปฏิทิน B');
      expect(currentList[1].id, 'cal_a');
      expect(currentList[1].title, 'ปฏิทิน A แก้ไขแล้ว');
      expect(currentList[1].orderIndex, 1); // คง orderIndex ล่าสุดไว้
    });
  });

  group('Task 2: CoreMasterCalendar Swipe Left & Right Tests', () {
    testWidgets('swiping left triggers onNextMonth and swiping right triggers onPreviousMonth', (WidgetTester tester) async {
      bool nextMonthCalled = false;
      bool prevMonthCalled = false;

      await tester.pumpWidget(
        buildTestWrapper(
          child: SizedBox(
            width: 360,
            height: 480,
            child: CoreMasterCalendar(
              focusedMonth: DateTime(2026, 9, 1),
              selectedDate: DateTime(2026, 9, 15),
              onPreviousMonth: () {
                prevMonthCalled = true;
              },
              onNextMonth: () {
                nextMonthCalled = true;
              },
              onToday: () {},
              onMonthYearSelected: (_) {},
              onDateSelected: (_) {},
              getEventsForDate: (_) => const [],
              eventStoreRevision: ValueNotifier(0),
            ),
          ),
        ),
      );

      expect(find.byType(CoreMasterCalendar), findsOneWidget);

      // ปัดไปทางซ้าย (Swipe Left -> -150px)
      await tester.drag(find.byType(CoreMasterCalendar), const Offset(-150, 0));
      await tester.pump();
      expect(nextMonthCalled, isTrue);

      // ปัดไปทางขวา (Swipe Right -> +150px)
      await tester.drag(find.byType(CoreMasterCalendar), const Offset(150, 0));
      await tester.pump();
      expect(prevMonthCalled, isTrue);
    });
  });

  group('Task 3: ShelfSleepingCatCover Tests', () {
    testWidgets('renders long sleeping cat when isLoading is true, and dismisses when false', (WidgetTester tester) async {
      bool isDismissed = false;

      await tester.pumpWidget(
        buildTestWrapper(
          child: ShelfSleepingCatCover(
            isLoading: true,
            onDismissed: () {
              isDismissed = true;
            },
          ),
        ),
      );

      // แมวตัวยาวต้องเรนเดอร์ขณะ loading
      expect(find.byType(ShelfSleepingCatCover), findsOneWidget);
      expect(find.byType(SvgPicture), findsOneWidget);

      // เมื่อเปลี่ยนเป็น isLoading: false
      await tester.pumpWidget(
        buildTestWrapper(
          child: ShelfSleepingCatCover(
            isLoading: false,
            onDismissed: () {
              isDismissed = true;
            },
          ),
        ),
      );

      // รอแอนิเมชันสไลด์ออก (450ms)
      await tester.pump(const Duration(milliseconds: 500));
      expect(isDismissed, isTrue);
    });
  });
}
