import 'package:sqflite/sqflite.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/utils/app_assets.dart';
import '../entities/achievement_quest.dart';
import 'quest_track_evaluator.dart';

/// 📝 ตัวประเมินความสำเร็จหมวดหมู่งาน To-Do (ทำเสร็จตามจำนวน)
class TodoQuestEvaluator extends QuestTrackEvaluator {
  final AppDatabase _appDatabase;

  TodoQuestEvaluator({AppDatabase? appDatabase})
      : _appDatabase = appDatabase ?? AppDatabase.instance;

  @override
  String get category => 'todo';

  @override
  AchievementQuest get quest => const AchievementQuest(
        id: 'todo_master',
        category: 'todo',
        baseTitle: 'ผู้พิชิตงาน To-Do',
        iconAsset: MedalAssets.todoConst,
        tiers: [
          QuestTierRequirement(
            tier: MedalTier.bronze,
            targetValue: 10,
            title: 'ผู้เริ่มต้นจัดการ',
            description: 'ทำรายการ To-Do สำเร็จครบ 10 รายการ',
          ),
          QuestTierRequirement(
            tier: MedalTier.silver,
            targetValue: 50,
            title: 'นักจัดการมือโปร',
            description: 'ทำรายการ To-Do สำเร็จครบ 50 รายการ',
          ),
          QuestTierRequirement(
            tier: MedalTier.gold,
            targetValue: 100,
            title: 'ปรมาจารย์แห่งความสำเร็จ',
            description: 'ทำรายการ To-Do สำเร็จครบ 100 รายการ',
          ),
        ],
      );

  @override
  Future<int> getCurrentValue(String userId) async {
    try {
      final Database db = await _appDatabase.database;
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM calendar_events WHERE user_id = ? AND is_completed = 1',
        [userId],
      );
      if (result.isNotEmpty && result.first['count'] != null) {
        return (result.first['count'] as num).toInt();
      }
      return 0;
    } catch (_) {
      return 0;
    }
  }
}
