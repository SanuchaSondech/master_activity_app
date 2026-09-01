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

  // 🔔 Notifier สำหรับแจ้งเตือนเมื่อมีการเปลี่ยนแปลงกิจกรรม (เพิ่ม/ลบ/แก้ไข)
  final ValueNotifier<int> eventStoreRevision = ValueNotifier<int>(0);

  // 🪵 รายการเล่มปฏิทินบนหิ้ง (Shelf Calendars)
  final List<CalendarShelfItem> _shelfCalendars = [
    const CalendarShelfItem(
      style: CalendarStyle.basic1,
      title: 'งาน 💼',
      headerColor: Color(0xFFE07A5F),
    ),
    const CalendarShelfItem(
      style: CalendarStyle.basic2,
      title: 'ส่วนตัว 🏠',
      headerColor: Color(0xFF81B29A),
    ),
    const CalendarShelfItem(
      style: CalendarStyle.basic1,
      title: 'เที่ยว ✈️',
      headerColor: Color(0xFF64B5F6),
    ),
  ];

  // 🔔 Notifier สำหรับแจ้งเตือนเมื่อมีการเปลี่ยนแปลงปฏิทินบนหิ้ง (เพิ่ม/ลบ/แก้ไข)
  final ValueNotifier<int> shelfCalendarsRevision = ValueNotifier<int>(0);

  void _initMockData() {
    final now = DateTime.now();
    final todayHash = CalendarMatrixHelper.toDateHash(now);
    final tomorrowHash = CalendarMatrixHelper.toDateHash(now.add(const Duration(days: 1)));

    _eventStore[todayHash] = [
      CalendarEvent(
        id: 'evt-1',
        calendarId: 'work',
        calendarName: 'งาน 💼',
        category: 'ประชุม',
        icon: '💼',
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
        category: 'ซื้อของ',
        icon: '🐱',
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
        category: 'จองตั๋ว',
        icon: '✈️',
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
        category: 'ส่งงาน',
        icon: '💼',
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

  /// 🪵 จำลองการดึงข้อมูลรายการปฏิทินที่วางอยู่บนหิ้ง (Shelf Calendars - เล่มปฏิทิน/หน่วยใหญ่สุด)
  Future<List<CalendarShelfItem>> getShelfCalendars() async {
    return List.from(_shelfCalendars);
  }

  /// ➕ เพิ่มปฏิทินใหม่บนหิ้ง (Create Shelf Calendar)
  void addShelfCalendar(CalendarShelfItem item) {
    _shelfCalendars.add(item);
    shelfCalendarsRevision.value++;
  }

  /// ✏️ แก้ไขปฏิทินบนหิ้ง (Update Shelf Calendar)
  void updateShelfCalendar(int index, CalendarShelfItem item) {
    if (index >= 0 && index < _shelfCalendars.length) {
      _shelfCalendars[index] = item;
      shelfCalendarsRevision.value++;
    }
  }

  /// 🗑️ ลบปฏิทินบนหิ้ง (Delete Shelf Calendar)
  void deleteShelfCalendar(int index) {
    if (index >= 0 && index < _shelfCalendars.length) {
      _shelfCalendars.removeAt(index);
      shelfCalendarsRevision.value++;
    }
  }

  /// 📝 ดึงกิจกรรมของวันที่ระบุแบบ Synchronous (Time Complexity: O(1))
  List<CalendarEvent> getEventsForDateSync(DateTime date) {
    final int hash = CalendarMatrixHelper.toDateHash(date);
    return List.from(_eventStore[hash] ?? const []);
  }

  /// 📝 ดึงกิจกรรมของวันที่ระบุ (Time Complexity: O(1))
  Future<List<CalendarEvent>> getEventsForDate(DateTime date) async {
    return getEventsForDateSync(date);
  }

  /// ➕ เพิ่มกิจกรรมใหม่ (Time Complexity: O(1))
  void addEvent(CalendarEvent event) {
    final int hash = CalendarMatrixHelper.toDateHash(event.date);
    final currentList = _eventStore[hash] ?? [];
    _eventStore[hash] = [...currentList, event];
    eventStoreRevision.value++;
  }

  /// 🗑️ ลบกิจกรรม (Time Complexity: O(N))
  void deleteEvent(CalendarEvent event) {
    final int hash = CalendarMatrixHelper.toDateHash(event.date);
    final currentList = _eventStore[hash] ?? [];
    _eventStore[hash] = currentList.where((e) => e.id != event.id).toList();
    eventStoreRevision.value++;
  }

  /// 💾 บันทึกหรืออัปเดตกิจกรรมของวัน (Time Complexity: O(1))
  void saveEventsForDate(DateTime date, List<CalendarEvent> events) {
    final int hash = CalendarMatrixHelper.toDateHash(date);
    _eventStore[hash] = List.from(events);
    eventStoreRevision.value++;
  }
}
