import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/database/app_database.dart';
import 'quest_track_evaluator.dart';

/// 🔥 ตัวประเมินความสำเร็จหมวดหมู่สตรีคความต่อเนื่อง (Streak Days)
class StreakQuestEvaluator extends QuestTrackEvaluator {
  final AppDatabase _appDatabase;

  StreakQuestEvaluator({AppDatabase? appDatabase})
      : _appDatabase = appDatabase ?? AppDatabase.instance;

  @override
  String get category => 'streak';

  @override
  Future<int> getCurrentValue(String userId) async {
    try {
      final Database db = await _appDatabase.database;
      // ดึงรายชื่อวันที่ที่มีกิจกรรมสำเร็จ หรือมีบันทึกไดอารี่ เรียงจากล่าสุดย้อนหลัง
      final eventDates = await db.rawQuery(
        'SELECT DISTINCT event_date as d FROM calendar_events WHERE (user_id = ? OR user_id = ?) AND is_completed = 1 ORDER BY event_date DESC',
        [userId, 'guest_user'],
      );

      final Set<String> activeDates = eventDates
          .map((r) => r['d']?.toString() ?? '')
          .where((s) => s.isNotEmpty)
          .toSet();

      // หากใน Local ยังไม่มีข้อมูล ให้ลองดึงจาก Supabase
      if (activeDates.isEmpty) {
        try {
          final supabase = Supabase.instance.client;
          if (supabase.auth.currentSession != null && userId != 'guest_user') {
            final res = await supabase
                .from('calendar_events')
                .select('event_date')
                .eq('user_id', userId)
                .eq('is_completed', true);
            for (final r in res) {
              final d = r['event_date']?.toString();
              if (d != null && d.isNotEmpty) activeDates.add(d);
            }
          }
        } catch (_) {}
      }

      if (activeDates.isEmpty) return 0;

      final now = DateTime.now();
      int streak = 0;

      // ตรวจสอบย้อนหลังจากวันนี้ (หรือเมื่อวาน หากวันนี้ยังไม่เสร็จ)
      DateTime checkDate = DateTime(now.year, now.month, now.day);
      String dateStr = _formatDate(checkDate);

      if (!activeDates.contains(dateStr)) {
        // หากวันนี้ยังไม่มี ลองดูเมื่อวานว่ามีไหม
        checkDate = checkDate.subtract(const Duration(days: 1));
        dateStr = _formatDate(checkDate);
        if (!activeDates.contains(dateStr)) {
          return 0; // ไม่มีทั้งวันนี้และเมื่อวาน = streak 0
        }
      }

      while (activeDates.contains(dateStr)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
        dateStr = _formatDate(checkDate);
      }

      return streak;
    } catch (_) {
      return 0;
    }
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
