import 'package:uuid/uuid.dart';
import '../../../../../core/database/app_database.dart';

/// 📦 Data Source จัดการตาราง `local_pending_changes` (Outbox Queue ใน SQLite)
class LocalOutboxDataSource {
  final AppDatabase _dbHelper;
  static const _uuid = Uuid();

  LocalOutboxDataSource({AppDatabase? dbHelper})
      : _dbHelper = dbHelper ?? AppDatabase.instance;

  /// บันทึกรายการค้างส่งลงในคิว
  Future<void> recordPendingChange(
    String tableName,
    String recordId,
    String action,
    String? payloadJson,
  ) async {
    try {
      final db = await _dbHelper.database;
      final changeId = _uuid.v4();
      await db.insert('local_pending_changes', {
        'id': changeId,
        'table_name': tableName,
        'record_id': recordId,
        'action': action,
        'payload_json': payloadJson,
      });
    } catch (_) {}
  }

  /// ดึงรายการที่รอซิงค์ขึ้น Cloud
  Future<List<Map<String, dynamic>>> getPendingChanges() async {
    final db = await _dbHelper.database;
    return await db.query('local_pending_changes', orderBy: 'created_at ASC');
  }

  /// ลบรายการออกจากคิวเมื่อซิงค์สำเร็จ
  Future<void> removePendingChange(String changeId) async {
    final db = await _dbHelper.database;
    await db.delete('local_pending_changes', where: 'id = ?', whereArgs: [changeId]);
  }
}
