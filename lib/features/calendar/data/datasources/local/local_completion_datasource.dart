import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../../../../core/database/app_database.dart';
import 'local_outbox_datasource.dart';

/// 🎯 Data Source จัดการตาราง `event_completions` ใน Local SQLite
/// บันทึกประวัติการติ๊กทำกิจกรรมเสร็จรายวันของกิจกรรมทำซ้ำ (Recurring Events)
class LocalCompletionDataSource {
  final AppDatabase _dbHelper;
  final LocalOutboxDataSource _outbox;
  static const _uuid = Uuid();

  LocalCompletionDataSource({
    AppDatabase? dbHelper,
    LocalOutboxDataSource? outbox,
  })  : _dbHelper = dbHelper ?? AppDatabase.instance,
        _outbox = outbox ?? LocalOutboxDataSource(dbHelper: dbHelper);

  /// 🔑 สร้าง Deterministic UUIDv5 สำหรับ Completion แต่ละวัน
  /// รับประกันว่า id จะเหมือนเดิมเสมอทั้งตอน Insert และ Delete แม้ในโหมด Offline
  static String generateCompletionId(String eventId, String dateStr) {
    return _uuid.v5(Namespace.url.value, '$eventId-$dateStr');
  }


  /// ดึงรายชื่อวันที่ที่กิจกรรมนี้ทำเสร็จสมบูรณ์แล้ว
  Future<Set<String>> getCompletedDatesForEvent(String eventId) async {
    try {
      final db = await _dbHelper.database;
      final results = await db.query(
        'event_completions',
        columns: ['completed_date'],
        where: 'event_id = ?',
        whereArgs: [eventId],
      );
      return results
          .map((row) => (row['completed_date'] ?? '').toString())
          .where((s) => s.isNotEmpty)
          .toSet();
    } catch (e) {
      debugPrint('⚠️ getCompletedDatesForEvent error: $e');
      return {};
    }
  }

  /// ดึงข้อมูล Completions ของเดือนที่ระบุ (YYYY-MM)
  /// ส่งกลับเป็น Map: `{ eventId: Set<completed_dates> }`
  Future<Map<String, Set<String>>> getCompletionsForMonth(DateTime month) async {
    final Map<String, Set<String>> map = {};
    try {
      final db = await _dbHelper.database;
      final String startOfMonth =
          '${month.year.toString().padLeft(4, '0')}-${month.month.toString().padLeft(2, '0')}-01';
      final DateTime nextMonth = DateTime(month.year, month.month + 1, 1);
      final String endOfMonth =
          '${nextMonth.year.toString().padLeft(4, '0')}-${nextMonth.month.toString().padLeft(2, '0')}-01';

      final results = await db.rawQuery('''
        SELECT event_id, completed_date
        FROM event_completions
        WHERE completed_date >= ? AND completed_date < ?
      ''', [startOfMonth, endOfMonth]);

      for (final row in results) {
        final evId = row['event_id'] as String?;
        final dStr = row['completed_date'] as String?;
        if (evId != null && dStr != null) {
          map.putIfAbsent(evId, () => {}).add(dStr);
        }
      }
    } catch (e) {
      debugPrint('⚠️ getCompletionsForMonth error: $e');
    }
    return map;
  }

  /// บันทึกหรือยกเลิกสถานะทำเสร็จของกิจกรรมในวันที่ระบุ (Optimistic Local + Outbox)
  Future<void> setCompleted({
    required String eventId,
    required String dateStr,
    required bool isCompleted,
  }) async {
    final db = await _dbHelper.database;
    final completionId = generateCompletionId(eventId, dateStr);

    await db.transaction((txn) async {
      if (isCompleted) {
        final map = {
          'id': completionId,
          'event_id': eventId,
          'completed_date': dateStr,
          'created_at': DateTime.now().toUtc().toIso8601String(),
        };
        await txn.insert(
          'event_completions',
          map,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        await _outbox.recordPendingChange(
          'event_completions',
          completionId,
          'INSERT',
          jsonEncode(map),
          executor: txn,
        );
      } else {
        await txn.delete(
          'event_completions',
          where: 'id = ?',
          whereArgs: [completionId],
        );
        await _outbox.recordPendingChange(
          'event_completions',
          completionId,
          'DELETE',
          null,
          executor: txn,
        );
      }
    });
  }

  /// 🔄 ซิงค์ข้อมูล Completions ที่ดึงมาจาก Supabase Cloud ลง SQLite
  Future<void> syncFromServer(List<Map<String, dynamic>> records) async {
    if (records.isEmpty) return;
    try {
      final db = await _dbHelper.database;
      await db.transaction((txn) async {
        for (final r in records) {
          final id = r['id']?.toString() ??
              generateCompletionId(r['event_id'].toString(), r['completed_date'].toString());
          await txn.insert(
            'event_completions',
            {
              'id': id,
              'event_id': r['event_id'].toString(),
              'completed_date': r['completed_date'].toString(),
              'created_at': r['created_at']?.toString() ?? DateTime.now().toIso8601String(),
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      });
    } catch (e) {
      debugPrint('⚠️ LocalCompletionDataSource.syncFromServer error: $e');
    }
  }
}
