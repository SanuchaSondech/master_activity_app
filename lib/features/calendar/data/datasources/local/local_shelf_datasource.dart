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
  Future<List<CalendarShelfItem>> getCalendars({
    required String userId,
    bool autoSeedIfEmpty = false,
  }) async {
    final db = await _dbHelper.database;

    final List<Map<String, dynamic>> maps = await db.query(
      'calendars',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'order_index ASC',
    );

    if (maps.isEmpty && autoSeedIfEmpty) {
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

  /// 🔄 อัปเดตลำดับการจัดวาง (order_index) ของปฏิทินทั้งหมดบนหิ้งลง SQLite พร้อมหยอด Outbox
  Future<void> updateCalendarsOrder(
    List<CalendarShelfItem> items, {
    required String userId,
  }) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      for (int i = 0; i < items.length; i++) {
        final item = items[i];
        if (item.id == null) continue;
        await txn.update(
          'calendars',
          {'order_index': i},
          where: 'id = ? AND user_id = ?',
          whereArgs: [item.id, userId],
        );
        final map = item.toMap(userId: userId, orderIndex: i);
        map['id'] = item.id;
        await _outbox.recordPendingChange('calendars', item.id!, 'UPDATE', jsonEncode(map));
      }
    });
  }

  /// ลบเล่มปฏิทินใน SQLite พร้อมลงคิว Outbox
  Future<void> deleteCalendar(String calendarId) async {
    final db = await _dbHelper.database;

    await db.delete('calendar_events', where: 'calendar_id = ?', whereArgs: [calendarId]);
    await db.delete('calendars', where: 'id = ?', whereArgs: [calendarId]);

    await _outbox.recordPendingChange('calendars', calendarId, 'DELETE', null);
  }

  /// ซิงค์ข้อมูลเล่มปฏิทินที่ดึงมาจาก Supabase ลง SQLite
  /// ลบรายการที่ไม่อยู่บน Server และ Upsert รายการใหม่ โดยไม่สร้าง Pending Change ใน Outbox
  /// และต้องเคารพรายการที่ผู้ใช้เพิ่งเพิ่ม/ลบในเครื่องที่ยังรอส่ง (Pending Outbox)
  Future<void> syncFromServer(
    List<CalendarShelfItem> serverItems, {
    required String userId,
  }) async {
    final db = await _dbHelper.database;
    final pendingChanges = await _outbox.getPendingChanges();
    final pendingCalendarChanges =
        pendingChanges.where((c) => c['table_name'] == 'calendars').toList();
    final pendingDeletedIds = pendingCalendarChanges
        .where((c) => c['action'] == 'DELETE')
        .map((c) => c['record_id'] as String)
        .toSet();
    final pendingInsertedIds = pendingCalendarChanges
        .where((c) => c['action'] == 'INSERT')
        .map((c) => c['record_id'] as String)
        .toSet();

    await db.transaction((txn) async {
      final serverIds = serverItems.map((e) => e.id).whereType<String>().toList();
      // ไม่ลบ id ที่เพิ่งสร้างใหม่ในเครื่องและยังรอ sync ขึ้น Cloud
      final keepIds = {...serverIds, ...pendingInsertedIds}.toList();

      if (keepIds.isNotEmpty) {
        final placeholders = List.filled(keepIds.length, '?').join(',');
        await txn.delete(
          'calendars',
          where: 'user_id = ? AND id NOT IN ($placeholders)',
          whereArgs: [userId, ...keepIds],
        );
        await txn.delete(
          'calendar_events',
          where: 'user_id = ? AND calendar_id NOT IN ($placeholders)',
          whereArgs: [userId, ...keepIds],
        );
      } else {
        await txn.delete('calendars', where: 'user_id = ?', whereArgs: [userId]);
        await txn.delete('calendar_events', where: 'user_id = ?', whereArgs: [userId]);
      }

      for (int i = 0; i < serverItems.length; i++) {
        final item = serverItems[i];
        // หากผู้ใช้เพิ่งกดลบปฏิทินนี้ในเครื่องและยังรอส่ง Server ห้ามชุบชีวิตกลับมา
        if (item.id != null && pendingDeletedIds.contains(item.id)) {
          continue;
        }

        final map = item.toMap(userId: userId, orderIndex: i);
        map['id'] = item.id ?? _uuid.v4();
        await txn.insert(
          'calendars',
          map,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }
}
