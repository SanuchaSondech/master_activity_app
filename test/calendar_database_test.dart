import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/core/models/calendar_event_model.dart';
import 'package:master_activity_app/core/models/calendar_style.dart';
import 'package:master_activity_app/core/models/focus_canvas_element_model.dart';
import 'package:master_activity_app/core/widgets/mini_calendar_on_shelf/calendar_shelf.dart';
import 'package:uuid/uuid.dart';

void main() {
  group('Task DB-2: Database & Serialization Tests', () {
    const uuid = Uuid();

    test('CalendarEvent toMap uses event_date key according to Database Spec', () {
      final id = uuid.v4();
      final event = CalendarEvent(
        id: id,
        calendarId: 'cal-123',
        calendarName: 'งาน 💼',
        title: 'ประชุมประจำสัปดาห์',
        date: DateTime(2026, 9, 3),
        startTime: '09:00',
        endTime: '10:30',
        color: const Color(0xFFE07A5F),
        category: 'งานด่วน',
        icon: '💼',
      );

      final map = event.toMap(userId: 'user-456');

      expect(map['id'], id);
      expect(map['user_id'], 'user-456');
      expect(map['calendar_id'], 'cal-123');
      expect(map['title'], 'ประชุมประจำสัปดาห์');
      expect(map['event_date'], '2026-09-03');
      expect(map.containsKey('date'), isFalse, reason: 'Must use event_date according to DB Rule #3');
      expect(map['start_time'], '09:00');
      expect(map['end_time'], '10:30');
      expect(map['category'], 'งานด่วน');
      expect(map['icon'], '💼');
    });

    test('CalendarEvent fromMap correctly resolves joined calendars.title', () {
      final rawSupabaseRow = {
        'id': 'evt-001',
        'calendar_id': 'cal-001',
        'title': 'ซื้อกาแฟ ☕',
        'event_date': '2026-09-03',
        'color': '#81B29A',
        'is_all_day': false,
        'is_completed': true,
        // Joined object from Supabase: select('*, calendars(title)')
        'calendars': {
          'title': 'ส่วนตัว 🏠',
        },
      };

      final event = CalendarEvent.fromMap(rawSupabaseRow);

      expect(event.id, 'evt-001');
      expect(event.calendarId, 'cal-001');
      expect(event.calendarName, 'ส่วนตัว 🏠', reason: 'Must extract calendar title from joined table');
      expect(event.title, 'ซื้อกาแฟ ☕');
      expect(event.date.year, 2026);
      expect(event.date.month, 9);
      expect(event.date.day, 3);
      expect(event.isCompleted, isTrue);
    });

    test('CalendarShelfItem toMap and fromMap preserve style, title, and color', () {
      final shelfId = uuid.v4();
      final item = CalendarShelfItem(
        id: shelfId,
        style: CalendarStyle.basic2,
        title: 'การเงิน 💰',
        headerColor: const Color(0xFFF2CC8F),
      );

      final map = item.toMap(userId: 'user-789', orderIndex: 2);

      expect(map['id'], shelfId);
      expect(map['user_id'], 'user-789');
      expect(map['title'], 'การเงิน 💰');
      expect(map['style'], 'basic2');
      expect(map['order_index'], 2);

      final restored = CalendarShelfItem.fromMap(map);
      expect(restored.id, shelfId);
      expect(restored.title, 'การเงิน 💰');
      expect(restored.style, CalendarStyle.basic2);
      expect(restored.orderIndex, 2, reason: 'order_index must be accurately restored from Map');
    });

    test('FocusCanvasElement toMap and fromMap match focus_elements table schema', () {
      final elId = uuid.v4();
      final element = FocusCanvasElement(
        id: elId,
        type: FocusElementType.postit,
        date: DateTime(2026, 9, 3),
        centerX: 160.0,
        centerY: 140.0,
        width: 155.0,
        content: '• รดน้ำต้นไม้ 🌿',
        color: const Color(0xFFFEF9C3),
      );

      final map = element.toMap(userId: 'user-abc');

      expect(map['id'], elId);
      expect(map['user_id'], 'user-abc');
      expect(map['element_type'], 'postit');
      expect(map['target_date'], '2026-09-03');
      expect(map['center_x'], 160.0);
      expect(map['center_y'], 140.0);
      expect(map['width'], 155.0);
      expect(map['content'], '• รดน้ำต้นไม้ 🌿');

      final restored = FocusCanvasElement.fromMap(map);
      expect(restored.id, elId);
      expect(restored.type, FocusElementType.postit);
      expect(restored.content, '• รดน้ำต้นไม้ 🌿');
      expect(restored.date.day, 3);
    });

    test('FocusCanvasRepository clearAll clears in-memory state on database wipe', () {
      final date = DateTime(2026, 9, 28);
      FocusCanvasRepository.saveElements(date, [
        FocusCanvasElement(
          id: 'temp-1',
          type: FocusElementType.postit,
          date: date,
          centerX: 100,
          centerY: 100,
        ),
      ]);
      expect(FocusCanvasRepository.getElements(date), hasLength(1));

      FocusCanvasRepository.clearAll();
      expect(FocusCanvasRepository.getElements(date), isEmpty);
    });
  });
}
