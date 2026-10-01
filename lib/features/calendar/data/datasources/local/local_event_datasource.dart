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

  /// ดึงกิจกรรมทั้งหมดของเดือนที่ระบุจาก SQLite (รวมทั้ง Regular Events และ Recurring Master Events ที่ยังมีผล)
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
      WHERE e.user_id = ? AND (
        (e.recurrence_type IS NULL AND e.event_date >= ? AND e.event_date < ?)
        OR
        (e.recurrence_type IS NOT NULL AND e.event_date < ? AND (e.recurrence_until IS NULL OR e.recurrence_until >= ?))
      )
      ORDER BY e.event_date ASC, e.start_time ASC
    ''', [userId, startOfMonth, endOfMonth, endOfMonth, startOfMonth]);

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

  /// 🔄 ซิงค์กิจกรรมที่ดึงมาจาก Supabase ลง SQLite
  /// ลบรายการใน SQLite ที่ไม่อยู่บน Server (เคารพ Outbox ที่ยังค้างส่ง) และบันทึกข้อมูลจาก Server โดยไม่ใส่คิว Outbox
  Future<void> syncFromServer(
    List<CalendarEvent> serverEvents, {
    required String userId,
    DateTime? forDate,
    DateTime? forMonth,
  }) async {
    final db = await _dbHelper.database;
    final pendingChanges = await _outbox.getPendingChanges();
    final pendingEventChanges =
        pendingChanges.where((c) => c['table_name'] == 'calendar_events').toList();
    final pendingDeletedIds = pendingEventChanges
        .where((c) => c['action'] == 'DELETE')
        .map((c) => c['record_id'] as String)
        .toSet();
    final pendingInsertedIds = pendingEventChanges
        .where((c) => c['action'] == 'INSERT')
        .map((c) => c['record_id'] as String)
        .toSet();
    final pendingUpdatedIds = pendingEventChanges
        .where((c) => c['action'] == 'UPDATE')
        .map((c) => c['record_id'] as String)
        .toSet();

    await db.transaction((txn) async {
      final serverIds = serverEvents.map((e) => e.id).toSet();
      final keepIds = {...serverIds, ...pendingInsertedIds, ...pendingUpdatedIds}.toList();

      if (forDate != null) {
        final dateStr =
            '${forDate.year.toString().padLeft(4, '0')}-${forDate.month.toString().padLeft(2, '0')}-${forDate.day.toString().padLeft(2, '0')}';
        if (keepIds.isNotEmpty) {
          final placeholders = List.filled(keepIds.length, '?').join(',');
          await txn.delete(
            'calendar_events',
            where: 'user_id = ? AND event_date = ? AND id NOT IN ($placeholders)',
            whereArgs: [userId, dateStr, ...keepIds],
          );
        } else {
          await txn.delete(
            'calendar_events',
            where: 'user_id = ? AND event_date = ?',
            whereArgs: [userId, dateStr],
          );
        }
      } else if (forMonth != null) {
        final startOfMonth =
            '${forMonth.year.toString().padLeft(4, '0')}-${forMonth.month.toString().padLeft(2, '0')}-01';
        final nextMonth = DateTime(forMonth.year, forMonth.month + 1, 1);
        final endOfMonth =
            '${nextMonth.year.toString().padLeft(4, '0')}-${nextMonth.month.toString().padLeft(2, '0')}-01';
        if (keepIds.isNotEmpty) {
          final placeholders = List.filled(keepIds.length, '?').join(',');
          await txn.delete(
            'calendar_events',
            where: 'user_id = ? AND event_date >= ? AND event_date < ? AND id NOT IN ($placeholders)',
            whereArgs: [userId, startOfMonth, endOfMonth, ...keepIds],
          );
        } else {
          await txn.delete(
            'calendar_events',
            where: 'user_id = ? AND event_date >= ? AND event_date < ?',
            whereArgs: [userId, startOfMonth, endOfMonth],
          );
        }
      }

      for (final ev in serverEvents) {
        if (pendingDeletedIds.contains(ev.id) || pendingUpdatedIds.contains(ev.id)) {
          continue;
        }
        final map = ev.toMap(userId: userId);
        map['id'] = ev.id.isNotEmpty ? ev.id : _uuid.v4();
        map['is_all_day'] = ev.isAllDay ? 1 : 0;
        map['is_completed'] = ev.isCompleted ? 1 : 0;

        await txn.insert(
          'calendar_events',
          map,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }
}
