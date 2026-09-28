import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../../../../../core/database/app_database.dart';
import '../../../../../core/models/focus_canvas_element_model.dart';
import 'local_outbox_datasource.dart';

/// ✨ Data Source จัดการตาราง `focus_elements` (กระดาน Focus Canvas ใน SQLite)
class LocalFocusDataSource {
  final AppDatabase _dbHelper;
  final LocalOutboxDataSource _outbox;

  LocalFocusDataSource({
    AppDatabase? dbHelper,
    LocalOutboxDataSource? outbox,
  })  : _dbHelper = dbHelper ?? AppDatabase.instance,
        _outbox = outbox ?? LocalOutboxDataSource(dbHelper: dbHelper);

  String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  /// ดึงชิ้นส่วนของตกแต่ง/โพสต์อิททั้งหมดของวันนั้นจาก SQLite
  Future<List<FocusCanvasElement>> getElementsByDate(
    DateTime date, {
    required String userId,
  }) async {
    final db = await _dbHelper.database;
    final dateStr = _formatDate(date);

    final List<Map<String, dynamic>> maps = await db.query(
      'focus_elements',
      where: 'user_id = ? AND target_date = ?',
      whereArgs: [userId, dateStr],
    );

    return maps.map((m) => FocusCanvasElement.fromMap(m)).toList();
  }

  /// บันทึก/อัปเดตชิ้นส่วน 1 ชิ้นลง SQLite พร้อมหยอด Outbox
  Future<void> saveElement(
    FocusCanvasElement element, {
    required String userId,
  }) async {
    final db = await _dbHelper.database;
    final map = element.toMap(userId: userId);

    await db.insert(
      'focus_elements',
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    await _outbox.recordPendingChange('focus_elements', element.id, 'INSERT', jsonEncode(map));
  }

  /// ลบชิ้นส่วน 1 ชิ้นออกจาก SQLite พร้อมหยอด Outbox
  Future<void> deleteElement(String elementId) async {
    final db = await _dbHelper.database;

    await db.delete(
      'focus_elements',
      where: 'id = ?',
      whereArgs: [elementId],
    );

    await _outbox.recordPendingChange('focus_elements', elementId, 'DELETE', null);
  }

  /// บันทึกยกกระดานของวันนั้น (Sync ทั้งหมดของวัน)
  Future<void> saveAllElementsForDate(
    DateTime date,
    List<FocusCanvasElement> elements, {
    required String userId,
  }) async {
    final db = await _dbHelper.database;
    final dateStr = _formatDate(date);

    // ลบอันเก่าของวันนี้แล้วเซฟใหม่แบบ Atomic Transaction
    await db.transaction((txn) async {
      await txn.delete(
        'focus_elements',
        where: 'user_id = ? AND target_date = ?',
        whereArgs: [userId, dateStr],
      );

      for (final el in elements) {
        final map = el.toMap(userId: userId);
        await txn.insert(
          'focus_elements',
          map,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        await _outbox.recordPendingChange(
          'focus_elements',
          el.id,
          'INSERT',
          jsonEncode(map),
          executor: txn,
        );
      }
    });
  }

  /// 🔄 ซิงค์ Focus Elements ที่ดึงมาจาก Supabase ลง SQLite
  /// ลบรายการที่ไม่อยู่บน Server (เคารพ Outbox) และบันทึกข้อมูลจาก Server โดยไม่ใส่คิว Outbox
  Future<void> syncFromServer(
    List<FocusCanvasElement> serverElements, {
    required String userId,
    required DateTime forDate,
  }) async {
    final db = await _dbHelper.database;
    final dateStr = _formatDate(forDate);
    final pendingChanges = await _outbox.getPendingChanges();
    final pendingFocusChanges =
        pendingChanges.where((c) => c['table_name'] == 'focus_elements').toList();
    final pendingDeletedIds = pendingFocusChanges
        .where((c) => c['action'] == 'DELETE')
        .map((c) => c['record_id'] as String)
        .toSet();
    final pendingInsertedIds = pendingFocusChanges
        .where((c) => c['action'] == 'INSERT')
        .map((c) => c['record_id'] as String)
        .toSet();

    await db.transaction((txn) async {
      final serverIds = serverElements.map((e) => e.id).toSet();
      final keepIds = {...serverIds, ...pendingInsertedIds}.toList();

      if (keepIds.isNotEmpty) {
        final placeholders = List.filled(keepIds.length, '?').join(',');
        await txn.delete(
          'focus_elements',
          where: 'user_id = ? AND target_date = ? AND id NOT IN ($placeholders)',
          whereArgs: [userId, dateStr, ...keepIds],
        );
      } else {
        await txn.delete(
          'focus_elements',
          where: 'user_id = ? AND target_date = ?',
          whereArgs: [userId, dateStr],
        );
      }

      for (final el in serverElements) {
        if (pendingDeletedIds.contains(el.id)) {
          continue;
        }
        final map = el.toMap(userId: userId);
        await txn.insert(
          'focus_elements',
          map,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }
}
