import 'package:flutter/material.dart';
import '../../../../core/models/calendar_style.dart';
import '../../../../core/widgets/mini_calendar_on_shelf/mini_calendar_on_shelf.dart';

/// 🗄️ Mock DataSource สำหรับจำลองการดึงข้อมูลปฏิทินและกิจกรรม (Clean Architecture)
class CalendarMockDataSource {
  // Singleton instance
  static final CalendarMockDataSource instance = CalendarMockDataSource._internal();
  CalendarMockDataSource._internal();

  /// 🪵 จำลองการดึงข้อมูลรายการปฏิทินที่วางอยู่บนหิ้ง (Shelf Calendars)
  Future<List<CalendarShelfItem>> getShelfCalendars() async {
    // จำลอง Network/DB Delay เล็กน้อยแบบสมจริง
    await Future.delayed(const Duration(milliseconds: 100));

    return const [
      // ปฏิทินที่ 1: งาน
      CalendarShelfItem(
        style: CalendarStyle.basic1,
        title: 'งาน 💼',
      ),

      // ปฏิทินที่ 2: ส่วนตัว
      CalendarShelfItem(
        style: CalendarStyle.basic2,
        title: 'ส่วนตัว 🏠',
      ),

      // ปฏิทินที่ 3: ทริปเที่ยว (แถบสีฟ้าพาสเทล)
      CalendarShelfItem(
        style: CalendarStyle.basic1,
        title: 'เที่ยว ✈️',
        headerColor: Color(0xFF90CAF9),
      ),
    ];
  }
}
