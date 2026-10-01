import 'dart:math' as math;
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/models/focus_canvas_element_model.dart';
import 'quest_track_evaluator.dart';

/// ⏱️ ตัวประเมินความสำเร็จหมวดหมู่สมาธิและการจดบันทึก (Focus & Diary Notes)
class FocusQuestEvaluator extends QuestTrackEvaluator {
  final AppDatabase _appDatabase;

  FocusQuestEvaluator({AppDatabase? appDatabase})
      : _appDatabase = appDatabase ?? AppDatabase.instance;

  @override
  String get category => 'focus';

  @override
  Future<int> getCurrentValue(String userId) async {
    int localCount = 0;
    try {
      final Database db = await _appDatabase.database;
      // ตรวจสอบทั้ง userId ปัจจุบันและ guest_user ใน SQLite
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM focus_elements WHERE user_id = ? OR user_id = ?',
        [userId, 'guest_user'],
      );
      if (result.isNotEmpty && result.first['count'] != null) {
        localCount = (result.first['count'] as num).toInt();
      }
    } catch (_) {}

    int remoteCount = 0;
    try {
      final supabase = Supabase.instance.client;
      if (supabase.auth.currentSession != null && userId != 'guest_user') {
        final res = await supabase
            .from('focus_elements')
            .select()
            .eq('user_id', userId);

        remoteCount = res.length;

        // 🔄 Auto-Sync: หากบน Cloud มีข้อมูลมากกว่าใน Local (เช่น เพิ่งล็อกอินเข้ามาใหม่)
        // ให้ซิงก์ข้อมูลชิ้นส่วนทั้งหมดลง SQLite ทันที เพื่อให้ออฟไลน์ใช้งานได้โดยไม่ต้องกดเข้าแต่ละวัน
        if (localCount < remoteCount) {
          final Database db = await _appDatabase.database;
          await db.transaction((txn) async {
            for (final raw in res) {
              final element = FocusCanvasElement.fromMap(raw);
              final map = element.toMap(userId: userId);
              await txn.insert(
                'focus_elements',
                map,
                conflictAlgorithm: ConflictAlgorithm.replace,
              );
            }
          });
          localCount = remoteCount;
        }
      }
    } catch (_) {}

    return math.max(localCount, remoteCount);
  }
}

