import 'package:flutter/material.dart';

/// 📝 โมเดลข้อมูลกิจกรรมประจำวัน (Calendar Event Model)
class CalendarEvent {
  final String id;
  final String calendarId;    // รหัสปฏิทินที่สังกัด (เชื่อมกับปฏิทินบนหิ้ง)
  final String calendarName;  // ชื่อปฏิทิน เช่น "งาน", "ส่วนตัว", "สุขภาพ"
  final Color color;          // สีประจำหมวดหมู่ปฏิทิน
  final String title;         // ชื่อกิจกรรม
  final String? description;  // รายละเอียด / สถานที่
  final DateTime date;        // วันที่จัดกิจกรรม (YYYY-MM-DD)
  final String? startTime;    // เวลาเริ่มต้น เช่น "09:00"
  final String? endTime;      // เวลาสิ้นสุด เช่น "10:30"
  final bool isAllDay;        // เป็นกิจกรรมตลอดวันหรือไม่
  final bool isCompleted;     // สถานะเสร็จสิ้นแล้วหรือไม่

  const CalendarEvent({
    required this.id,
    required this.calendarId,
    required this.calendarName,
    required this.color,
    required this.title,
    this.description,
    required this.date,
    this.startTime,
    this.endTime,
    this.isAllDay = false,
    this.isCompleted = false,
  });

  CalendarEvent copyWith({
    String? id,
    String? calendarId,
    String? calendarName,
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
