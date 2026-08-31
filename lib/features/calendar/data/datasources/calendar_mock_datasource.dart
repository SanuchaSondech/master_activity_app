import 'package:flutter/material.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/models/calendar_style.dart';
import '../../../../core/widgets/mini_calendar_on_shelf/mini_calendar_on_shelf.dart';

/// 🗄️ Mock DataSource สำหรับจำลองการดึงข้อมูลปฏิทินและกิจกรรม (Clean Architecture)
class CalendarMockDataSource {
  // Singleton instance
  static final CalendarMockDataSource instance = CalendarMockDataSource._internal();
  CalendarMockDataSource._internal();

  /// 🪵 จำลองการดึงข้อมูลรายการปฏิทินที่วางอยู่บนหิ้ง (Shelf Calendars)
  Future<List<CalendarShelfItem>> getShelfCalendars() async {
    await Future.delayed(const Duration(milliseconds: 50));

    return const [
      // ปฏิทินที่ 1: งาน (สีส้ม Terracotta)
      CalendarShelfItem(
        style: CalendarStyle.basic1,
        title: 'งาน 💼',
        headerColor: Color(0xFFE07A5F),
      ),

      // ปฏิทินที่ 2: ส่วนตัว (สีเขียว Sage Green)
      CalendarShelfItem(
        style: CalendarStyle.basic2,
        title: 'ส่วนตัว 🏠',
        headerColor: Color(0xFF81B29A),
      ),

      // ปฏิทินที่ 3: เที่ยว & กิจกรรม (สีฟ้าพาสเทล)
      CalendarShelfItem(
        style: CalendarStyle.basic1,
        title: 'เที่ยว ✈️',
        headerColor: Color(0xFF64B5F6),
      ),
    ];
  }

  /// 📝 จำลองการดึงกิจกรรมของวันที่ระบุ (โดยค่าเริ่มต้นมีกิจกรรมของวันนี้เตรียมไว้)
  Future<List<CalendarEvent>> getEventsForDate(DateTime date) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final now = DateTime.now();

    // รายการกิจกรรมจำลอง
    final List<CalendarEvent> allMockEvents = [
      // 📌 กิจกรรมของวันนี้ (Today)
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

      // 📌 กิจกรรมของวันพรุ่งนี้ (Tomorrow)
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

    // กรองเฉพาะกิจกรรมที่ตรงกับวันที่ส่งเข้ามา
    return allMockEvents.where((evt) => evt.isSameDay(date)).toList();
  }
}
