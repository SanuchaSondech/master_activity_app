import 'dart:convert';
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

  /// แปลงเป็น Map (JSON Map สำหรับ Supabase Database & SQLite)
  /// ใช้ key 'event_date' ตามมาตรฐาน Database Schema
  Map<String, dynamic> toMap({String? userId}) {
    final dateStr =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return {
      'id': id,
      'user_id': ?userId,
      'calendar_id': calendarId,
      'title': title,
      'description': description,
      'event_date': dateStr,
      'start_time': startTime,
      'end_time': endTime,
      'is_all_day': isAllDay,
      'is_completed': isCompleted,
      'category': category,
      'icon': icon,
      'color': '#${color.toARGB32().toRadixString(16).padLeft(8, '0')}',
    };
  }

  /// สร้าง CalendarEvent จาก Map (รองรับทั้ง SQLite, Supabase REST API และการ JOIN ตาราง)
  factory CalendarEvent.fromMap(Map<String, dynamic> map, {String? defaultCalendarName}) {
    Color parseColor(dynamic val) {
      if (val is int) return Color(val);
      if (val is String) {
        String clean = val.replaceFirst('#', '');
        if (clean.length == 6) clean = 'FF$clean';
        final int? parsed = int.tryParse(clean, radix: 16);
        if (parsed != null) return Color(parsed);
      }
      return const Color(0xFFE07A5F);
    }

    DateTime parseDate(dynamic val) {
      if (val is DateTime) return val;
      if (val is String) {
        final parsed = DateTime.tryParse(val);
        if (parsed != null) return parsed;
      }
      return DateTime.now();
    }

    // แก้ปัญหาตาราง calendar_events ไม่มีคอลัมน์ calendar_name
    // โดยดึงจาก Map ที่ JOIN ตาราง calendars หรือใช้ค่า Fallback
    String resolveCalendarName() {
      if (defaultCalendarName != null && defaultCalendarName.isNotEmpty) {
        return defaultCalendarName;
      }
      if (map['calendars'] is Map && (map['calendars'] as Map)['title'] != null) {
        return (map['calendars']['title']).toString();
      }
      return (map['calendar_name'] ?? map['calendarName'] ?? 'ปฏิทินทั่วไป 📅').toString();
    }

    bool parseBool(dynamic val) {
      if (val is bool) return val;
      if (val is int) return val == 1;
      return false;
    }

    return CalendarEvent(
      id: (map['id'] ?? '').toString(),
      calendarId: (map['calendar_id'] ?? map['calendarId'] ?? 'general').toString(),
      calendarName: resolveCalendarName(),
      category: map['category'] as String?,
      icon: map['icon'] as String?,
      color: parseColor(map['color']),
      title: (map['title'] ?? '').toString(),
      description: map['description'] as String?,
      date: parseDate(map['event_date'] ?? map['date']),
      startTime: (map['start_time'] ?? map['startTime']) as String?,
      endTime: (map['end_time'] ?? map['endTime']) as String?,
      isAllDay: parseBool(map['is_all_day'] ?? map['isAllDay']),
      isCompleted: parseBool(map['is_completed'] ?? map['isCompleted']),
    );
  }

  String toJson() => json.encode(toMap());

  factory CalendarEvent.fromJson(String source) =>
      CalendarEvent.fromMap(json.decode(source) as Map<String, dynamic>);
}
