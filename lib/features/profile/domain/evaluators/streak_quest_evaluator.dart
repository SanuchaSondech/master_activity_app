import 'package:sqflite/sqflite.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/utils/app_assets.dart';
import '../entities/achievement_quest.dart';
import 'quest_track_evaluator.dart';

/// 🔥 ตัวประเมินความสำเร็จหมวดหมู่สตรีคความต่อเนื่อง (Streak Days)
class StreakQuestEvaluator extends QuestTrackEvaluator {
  final AppDatabase _appDatabase;

  StreakQuestEvaluator({AppDatabase? appDatabase})
      : _appDatabase = appDatabase ?? AppDatabase.instance;

  @override
  String get category => 'streak';

  @override
  AchievementQuest get quest => const AchievementQuest(
        id: 'streak_legend',
        category: 'streak',
        baseTitle: 'ตำนานแห่งความสม่ำเสมอ',
        iconAsset: MedalAssets.streakConst,
        tiers: [
          QuestTierRequirement(
            tier: MedalTier.bronze,
            targetValue: 3,
            title: 'วินัยเริ่มต้น',
            description: 'ทำกิจกรรมต่อเนื่องติดต่อกัน 3 วัน',
          ),
          QuestTierRequirement(
            tier: MedalTier.silver,
            targetValue: 7,
            title: 'ผู้พิชิตสัปดาห์',
            description: 'ทำกิจกรรมต่อเนื่องติดต่อกัน 7 วัน',
          ),
          QuestTierRequirement(
            tier: MedalTier.gold,
            targetValue: 30,
            title: 'ตำนาน 30 วันไม่สะดุด',
            description: 'ทำกิจกรรมต่อเนื่องติดต่อกัน 30 วัน',
          ),
        ],
      );

  @override
  Future<int> getCurrentValue(String userId) async {
    try {
      final Database db = await _appDatabase.database;
      // ดึงรายชื่อวันที่ที่มีกิจกรรมสำเร็จ หรือมีบันทึกไดอารี่ เรียงจากล่าสุดย้อนหลัง
      final eventDates = await db.rawQuery(
        'SELECT DISTINCT event_date as d FROM calendar_events WHERE user_id = ? AND is_completed = 1 ORDER BY event_date DESC',
        [userId],
      );

      if (eventDates.isEmpty) return 0;

      final Set<String> activeDates = eventDates
          .map((r) => r['d']?.toString() ?? '')
          .where((s) => s.isNotEmpty)
          .toSet();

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
