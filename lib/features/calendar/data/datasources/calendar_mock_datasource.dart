import 'package:flutter/material.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/models/calendar_style.dart';
import '../../../../core/utils/calendar_matrix_helper.dart';
import '../../../../core/widgets/mini_calendar_on_shelf/mini_calendar_on_shelf.dart';

/// 🗄️ Mock DataSource สำหรับจำลองการดึงข้อมูลปฏิทินและกิจกรรม (Clean Architecture + O(1) Indexing)
class CalendarMockDataSource {
  // Singleton instance
  static final CalendarMockDataSource instance = CalendarMockDataSource._internal();
  CalendarMockDataSource._internal() {
    _initMockData();
  }

  // 🚀 O(1) Event Store Index: DateHash -> List<CalendarEvent>
  final Map<int, List<CalendarEvent>> _eventStore = {};

  void _initMockData() {
    final now = DateTime.now();
    final todayHash = CalendarMatrixHelper.toDateHash(now);
    final tomorrowHash = CalendarMatrixHelper.toDateHash(now.add(const Duration(days: 1)));

    _eventStore[todayHash] = [
      CalendarEvent(
        id: 'evt-1',
        calendarId: 'work',
        calendarName: 'งาน 💼',
        color: const Color(0xFFE07A5F),
        title: 'ประชุมสรุปแผนงานประจำสัปดาห์ (Sprint Review)',
        description: 'ห้องประชุมออนไลน์ Google Meet',
        date: DateTime(now.year, now.month, now.day),
        startTime: '09:30',
        endTime: '10:30',
        isCompleted: true,
      ),
      CalendarEvent(
        id: 'evt-2',
        calendarId: 'personal',
        calendarName: 'ส่วนตัว 🏠',
        color: const Color(0xFF81B29A),
        title: 'ซื้อของเข้าบ้านและให้อาหารแมว 🐱',
        description: 'ซูเปอร์มาร์เก็ตใกล้บ้าน',
        date: DateTime(now.year, now.month, now.day),
        startTime: '17:00',
        endTime: '18:00',
        isCompleted: false,
      ),
      CalendarEvent(
        id: 'evt-3',
        calendarId: 'travel',
        calendarName: 'เที่ยว ✈️',
        color: const Color(0xFF64B5F6),
        title: 'จองตั๋วเครื่องบินทริปเชียงใหม่ ⛰️',
        description: 'เที่ยวบินช่วงวันหยุดยาว',
        date: DateTime(now.year, now.month, now.day),
        isAllDay: true,
        isCompleted: false,
      ),
    ];

    _eventStore[tomorrowHash] = [
      CalendarEvent(
        id: 'evt-4',
        calendarId: 'work',
        calendarName: 'งาน 💼',
        color: const Color(0xFFE07A5F),
        title: 'ส่งมอบงานออกแบบ UI ปฏิทินเวอร์ชันใหม่',
        description: 'Figma & GitHub Repository',
        date: DateTime(now.year, now.month, now.day + 1),
        startTime: '14:00',
        endTime: '16:00',
        isCompleted: false,
      ),
    ];
  }

  /// 🪵 จำลองการดึงข้อมูลรายการปฏิทินที่วางอยู่บนหิ้ง (Shelf Calendars)
  Future<List<CalendarShelfItem>> getShelfCalendars() async {
    return const [
      CalendarShelfItem(
        style: CalendarStyle.basic1,
        title: 'งาน 💼',
        headerColor: Color(0xFFE07A5F),
      ),
      CalendarShelfItem(
        style: CalendarStyle.basic2,
        title: 'ส่วนตัว 🏠',
        headerColor: Color(0xFF81B29A),
      ),
      CalendarShelfItem(
        style: CalendarStyle.basic1,
        title: 'เที่ยว ✈️',
        headerColor: Color(0xFF64B5F6),
      ),
    ];
  }

  /// 📝 ดึงกิจกรรมของวันที่ระบุ (Time Complexity: O(1))
  Future<List<CalendarEvent>> getEventsForDate(DateTime date) async {
    final int hash = CalendarMatrixHelper.toDateHash(date);
    return List.from(_eventStore[hash] ?? const []);
  }

  /// 💾 บันทึกหรืออัปเดตกิจกรรมของวัน (Time Complexity: O(1))
  void saveEventsForDate(DateTime date, List<CalendarEvent> events) {
    final int hash = CalendarMatrixHelper.toDateHash(date);
    _eventStore[hash] = List.from(events);
  }
}
