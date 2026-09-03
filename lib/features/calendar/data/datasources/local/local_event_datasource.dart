import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../../../../core/database/app_database.dart';
import '../../../../../core/models/calendar_event_model.dart';
import 'local_outbox_datasource.dart';

/// 📅 Data Source จัดการตาราง `calendar_events` (กิจกรรมใน SQLite)
class LocalEventDataSource {
  final AppDatabase _dbHelper;
  final LocalOutboxDataSource _outbox;
  static const _uuid = Uuid();

  LocalEventDataSource({
    AppDatabase? dbHelper,
    LocalOutboxDataSource? outbox,
  })  : _dbHelper = dbHelper ?? AppDatabase.instance,
        _outbox = outbox ?? LocalOutboxDataSource(dbHelper: dbHelper);

  /// ดึงกิจกรรมทั้งหมดของเดือนที่ระบุจาก SQLite
  Future<List<CalendarEvent>> getEventsForMonth(DateTime month, {required String userId}) async {
    final db = await _dbHelper.database;

    final String startOfMonth =
        '${month.year.toString().padLeft(4, '0')}-${month.month.toString().padLeft(2, '0')}-01';
    final DateTime nextMonth = DateTime(month.year, month.month + 1, 1);
    final String endOfMonth =
        '${nextMonth.year.toString().padLeft(4, '0')}-${nextMonth.month.toString().padLeft(2, '0')}-01';

    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT e.*, c.title AS calendar_name
      FROM calendar_events e
      LEFT JOIN calendars c ON e.calendar_id = c.id
      WHERE e.user_id = ? AND e.event_date >= ? AND e.event_date < ?
      ORDER BY e.event_date ASC, e.start_time ASC
    ''', [userId, startOfMonth, endOfMonth]);

    return maps.map((m) => CalendarEvent.fromMap(m)).toList();
  }

  /// ดึงกิจกรรมของวันที่ระบุจาก SQLite
  Future<List<CalendarEvent>> getEventsForDate(DateTime date, {required String userId}) async {
    final db = await _dbHelper.database;
    final String dateStr =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT e.*, c.title AS calendar_name
      FROM calendar_events e
      LEFT JOIN calendars c ON e.calendar_id = c.id
      WHERE e.user_id = ? AND e.event_date = ?
      ORDER BY e.start_time ASC
    ''', [userId, dateStr]);

    return maps.map((m) => CalendarEvent.fromMap(m)).toList();
  }

  /// บันทึกกิจกรรมใหม่ลง SQLite พร้อมลงคิว Outbox
  Future<void> insertEvent(CalendarEvent event, {required String userId}) async {
    final db = await _dbHelper.database;
    final String id = event.id.isNotEmpty ? event.id : _uuid.v4();

    final map = event.toMap(userId: userId);
    map['id'] = id;
    map['is_all_day'] = event.isAllDay ? 1 : 0;
    map['is_completed'] = event.isCompleted ? 1 : 0;

    await db.insert(
      'calendar_events',
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    await _outbox.recordPendingChange('calendar_events', id, 'INSERT', jsonEncode(map));
  }

  /// แก้ไขกิจกรรมใน SQLite พร้อมลงคิว Outbox
  Future<void> updateEvent(CalendarEvent event, {required String userId}) async {
    final db = await _dbHelper.database;

    final map = event.toMap(userId: userId);
    map['is_all_day'] = event.isAllDay ? 1 : 0;
    map['is_completed'] = event.isCompleted ? 1 : 0;

    await db.update(
      'calendar_events',
      map,
      where: 'id = ? AND user_id = ?',
      whereArgs: [event.id, userId],
    );

    await _outbox.recordPendingChange('calendar_events', event.id, 'UPDATE', jsonEncode(map));
  }

  /// ลบกิจกรรมใน SQLite พร้อมลงคิว Outbox
  Future<void> deleteEvent(String eventId) async {
    final db = await _dbHelper.database;

    await db.delete(
      'calendar_events',
      where: 'id = ?',
      whereArgs: [eventId],
    );

    await _outbox.recordPendingChange('calendar_events', eventId, 'DELETE', null);
  }
}
