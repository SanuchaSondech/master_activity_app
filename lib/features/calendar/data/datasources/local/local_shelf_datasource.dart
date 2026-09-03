import 'dart:convert';
import 'dart:ui';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../../../../core/database/app_database.dart';
import '../../../../../core/models/calendar_style.dart';
import '../../../../../core/widgets/mini_calendar_on_shelf/calendar_shelf.dart';
import 'local_outbox_datasource.dart';

/// 🪵 Data Source จัดการตาราง `calendars` (หิ้งปฏิทินใน SQLite)
class LocalShelfDataSource {
  final AppDatabase _dbHelper;
  final LocalOutboxDataSource _outbox;
  static const _uuid = Uuid();

  LocalShelfDataSource({
    AppDatabase? dbHelper,
    LocalOutboxDataSource? outbox,
  })  : _dbHelper = dbHelper ?? AppDatabase.instance,
        _outbox = outbox ?? LocalOutboxDataSource(dbHelper: dbHelper);

  /// ดึงเล่มปฏิทินทั้งหมดของ User จาก SQLite
  Future<List<CalendarShelfItem>> getCalendars({required String userId}) async {
    final db = await _dbHelper.database;

    final List<Map<String, dynamic>> maps = await db.query(
      'calendars',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'order_index ASC',
    );

    if (maps.isEmpty) {
      final defaultItem = CalendarShelfItem(
        id: _uuid.v4(),
        title: 'ปฏิทินทั่วไป 📅',
        style: CalendarStyle.basic1,
        headerColor: const Color(0xFFE07A5F),
      );
      await insertCalendar(defaultItem, userId: userId);
      return [defaultItem];
    }

    return maps.map((m) => CalendarShelfItem.fromMap(m)).toList();
  }

  /// บันทึกเล่มปฏิทินลง SQLite พร้อมลงคิว Outbox
  Future<void> insertCalendar(CalendarShelfItem item, {required String userId}) async {
    final db = await _dbHelper.database;
    final String id = item.id ?? _uuid.v4();

    final map = item.toMap(userId: userId);
    map['id'] = id;

    await db.insert(
      'calendars',
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    await _outbox.recordPendingChange('calendars', id, 'INSERT', jsonEncode(map));
  }

  /// อัปเดตเล่มปฏิทินใน SQLite พร้อมลงคิว Outbox
  Future<void> updateCalendar(CalendarShelfItem item, {required String userId}) async {
    if (item.id == null) return;
    final db = await _dbHelper.database;

    final map = item.toMap(userId: userId);

    await db.update(
      'calendars',
      map,
      where: 'id = ? AND user_id = ?',
      whereArgs: [item.id, userId],
    );

    await _outbox.recordPendingChange('calendars', item.id!, 'UPDATE', jsonEncode(map));
  }

  /// ลบเล่มปฏิทินใน SQLite พร้อมลงคิว Outbox
  Future<void> deleteCalendar(String calendarId) async {
    final db = await _dbHelper.database;

    await db.delete('calendar_events', where: 'calendar_id = ?', whereArgs: [calendarId]);
    await db.delete('calendars', where: 'id = ?', whereArgs: [calendarId]);

    await _outbox.recordPendingChange('calendars', calendarId, 'DELETE', null);
  }
}
