import 'package:sqflite/sqflite.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/utils/app_assets.dart';
import '../entities/achievement_quest.dart';
import 'quest_track_evaluator.dart';

/// ⏱️ ตัวประเมินความสำเร็จหมวดหมู่สมาธิและการจดบันทึก (Focus & Diary Notes)
class FocusQuestEvaluator extends QuestTrackEvaluator {
  final AppDatabase _appDatabase;

  FocusQuestEvaluator({AppDatabase? appDatabase})
      : _appDatabase = appDatabase ?? AppDatabase.instance;

  @override
  String get category => 'focus';

  @override
  AchievementQuest get quest => const AchievementQuest(
        id: 'focus_champion',
        category: 'focus',
        baseTitle: 'ยอดสมาธิ & ไดอารี่',
        iconAsset: MedalAssets.focusConst,
        tiers: [
          QuestTierRequirement(
            tier: MedalTier.bronze,
            targetValue: 5,
            title: 'จุดเริ่มต้นแห่งสมาธิ',
            description: 'สร้างบันทึกและสมาธิครบ 5 ครั้ง',
          ),
          QuestTierRequirement(
            tier: MedalTier.silver,
            targetValue: 20,
            title: 'ผู้มุ่งมั่นแน่วแน่',
            description: 'สร้างบันทึกและสมาธิครบ 20 ครั้ง',
          ),
          QuestTierRequirement(
            tier: MedalTier.gold,
            targetValue: 50,
            title: 'จิตสงบนิ่งดั่งขุนเขา',
            description: 'สร้างบันทึกและสมาธิครบ 50 ครั้ง',
          ),
        ],
      );

  @override
  Future<int> getCurrentValue(String userId) async {
    try {
      final Database db = await _appDatabase.database;
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM focus_elements WHERE user_id = ?',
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
