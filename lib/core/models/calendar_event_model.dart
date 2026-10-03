import 'dart:convert';
import 'package:flutter/material.dart';
import '../utils/color_utils.dart';
import 'event_recurrence_rule.dart';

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
  final EventRecurrenceRule? recurrenceRule; // กติกาการทำซ้ำ
  final String? masterEventId;    // รหัสอ้างอิง Master Event (สำหรับ Virtual Occurrences ป้องกัน ID ชนกัน)

  CalendarEvent({
    required this.id,
    required this.calendarId,
    required this.calendarName,
    this.category,
    this.icon,
    required this.color,
    required this.title,
    this.description,
    required DateTime date,
    this.startTime,
    this.endTime,
    this.isAllDay = false,
    this.isCompleted = false,
    this.recurrenceRule,
    this.masterEventId,
  }) : date = DateTime(date.toLocal().year, date.toLocal().month, date.toLocal().day);

  /// เช็คว่าเป็นกิจกรรมที่เกิดขึ้นซ้ำหรือไม่
  bool get isRecurring =>
      recurrenceRule != null && recurrenceRule!.frequency != RecurrenceFrequency.none;

  /// เช็คว่าเป็นอินสแตนซ์เสมือนที่ถูกคลี่แสดงใน RAM หรือไม่
  bool get isVirtualOccurrence =>
      masterEventId != null && masterEventId != id;

  /// ดึงรหัส Master ID ที่แท้จริงของกิจกรรม
  String get actualMasterId => masterEventId ?? id;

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
    EventRecurrenceRule? recurrenceRule,
    String? masterEventId,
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
      recurrenceRule: recurrenceRule ?? this.recurrenceRule,
      masterEventId: masterEventId ?? this.masterEventId,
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
    final map = <String, dynamic>{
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
      'color': ColorUtils.toHex(color),
    };

    if (recurrenceRule != null) {
      map.addAll(recurrenceRule!.toMap());
    } else {
      map['recurrence_type'] = null;
      map['recurrence_end_type'] = null;
      map['recurrence_count'] = null;
      map['recurrence_until'] = null;
    }

    return map;
  }

  /// สร้าง CalendarEvent จาก Map (รองรับทั้ง SQLite, Supabase REST API และการ JOIN ตาราง)
  factory CalendarEvent.fromMap(Map<String, dynamic> map, {String? defaultCalendarName}) {
    DateTime parseDate(dynamic val) {
      if (val is DateTime) {
        final local = val.toLocal();
        return DateTime(local.year, local.month, local.day);
      }
      if (val is String) {
        final parsed = DateTime.tryParse(val);
        if (parsed != null) {
          final local = parsed.toLocal();
          return DateTime(local.year, local.month, local.day);
        }
      }
      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day);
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
      color: ColorUtils.parse(map['color'], fallback: const Color(0xFFE07A5F)),
      title: (map['title'] ?? '').toString(),
      description: map['description'] as String?,
      date: parseDate(map['event_date'] ?? map['date']),
      startTime: (map['start_time'] ?? map['startTime']) as String?,
      endTime: (map['end_time'] ?? map['endTime']) as String?,
      isAllDay: parseBool(map['is_all_day'] ?? map['isAllDay']),
      isCompleted: parseBool(map['is_completed'] ?? map['isCompleted']),
      recurrenceRule: EventRecurrenceRule.fromMap(map),
      masterEventId: map['master_event_id'] as String?,
    );
  }

  String toJson() => json.encode(toMap());

  factory CalendarEvent.fromJson(String source) =>
      CalendarEvent.fromMap(json.decode(source) as Map<String, dynamic>);
}
