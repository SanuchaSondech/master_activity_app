import 'package:flutter/material.dart';

/// 📝 โมเดลข้อมูลกิจกรรมประจำวัน (Calendar Event Model)
/// โครงสร้างลำดับชั้น (Hierarchy):
///   - [calendarBookTitle] : 📖 เล่มปฏิทินบนหิ้ง (หน่วยใหญ่ที่สุด เช่น "งาน 💼", "ส่วนตัว 🏠")
///   - [category]          : 📁 หมวดหมู่ย่อย (Sub-category เช่น "ประชุม", "ซื้อของ")
///   - [icon]              : ✨ ไอคอนสัญลักษณ์ (Icon/Emoji เช่น "💼", "🛒")
class CalendarEvent {
  final String id;
  final String calendarId;        // รหัสเล่มปฏิทิน (เช่น "work", "personal")
  final String calendarName;      // ชื่อเล่มปฏิทินบนหิ้ง (เช่น "งาน 💼", "ส่วนตัว 🏠")
  final String? category;         // หมวดหมู่ย่อย (เช่น "ประชุม", "ซื้อของ")
  final String? icon;             // ไอคอนสัญลักษณ์ (เช่น "💼", "🐱")
  final Color color;              // สีประจำกิจกรรม
  final String title;             // ชื่อกิจกรรม / สิ่งที่ต้องทำ
  final String? description;      // รายละเอียด / สถานที่
  final DateTime date;            // วันที่จัดกิจกรรม (YYYY-MM-DD)
  final String? startTime;        // เวลาเริ่มต้น เช่น "09:00"
  final String? endTime;          // เวลาสิ้นสุด เช่น "10:30"
  final bool isAllDay;            // เป็นกิจกรรมตลอดวันหรือไม่
  final bool isCompleted;         // สถานะเสร็จสิ้นแล้วหรือไม่

  const CalendarEvent({
    required this.id,
    required this.calendarId,
    required this.calendarName,
    this.category,
    this.icon,
    required this.color,
    required this.title,
    this.description,
    required this.date,
    this.startTime,
    this.endTime,
    this.isAllDay = false,
    this.isCompleted = false,
  });

  /// ดึงชื่อเล่มปฏิทินหลัก (หน่วยใหญ่ที่สุด)
  String get calendarBookTitle => calendarName;

  CalendarEvent copyWith({
    String? id,
    String? calendarId,
    String? calendarName,
    String? category,
    String? icon,
    Color? color,
    String? title,
    String? description,
    DateTime? date,
    String? startTime,
    String? endTime,
    bool? isAllDay,
    bool? isCompleted,
  }) {
    return CalendarEvent(
      id: id ?? this.id,
      calendarId: calendarId ?? this.calendarId,
      calendarName: calendarName ?? this.calendarName,
      category: category ?? this.category,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isAllDay: isAllDay ?? this.isAllDay,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  /// เช็คว่ากิจกรรมนี้จัดในวันที่ระบุหรือไม่
  bool isSameDay(DateTime targetDate) {
    return date.year == targetDate.year &&
        date.month == targetDate.month &&
        date.day == targetDate.day;
  }
}
