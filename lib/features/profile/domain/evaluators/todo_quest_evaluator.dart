import 'dart:math' as math;
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/utils/app_assets.dart';
import '../entities/achievement_quest.dart';
import 'quest_track_evaluator.dart';

/// 📝 ตัวประเมินความสำเร็จหมวดหมู่งาน To-Do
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
            description: 'สร้างหรือทำรายการ To-Do ครบ 10 รายการ',
          ),
          QuestTierRequirement(
            tier: MedalTier.silver,
            targetValue: 50,
            title: 'นักจัดการมือโปร',
            description: 'สร้างหรือทำรายการ To-Do ครบ 50 รายการ',
          ),
          QuestTierRequirement(
            tier: MedalTier.gold,
            targetValue: 100,
            title: 'ปรมาจารย์แห่งความสำเร็จ',
            description: 'สร้างหรือทำรายการ To-Do ครบ 100 รายการ',
          ),
        ],
      );

  @override
  Future<int> getCurrentValue(String userId) async {
    int localCount = 0;
    try {
      final Database db = await _appDatabase.database;
      // ตรวจสอบทั้ง userId ปัจจุบันและ guest_user ใน SQLite
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM calendar_events WHERE user_id = ? OR user_id = ?',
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
            .from('calendar_events')
            .select('id')
            .eq('user_id', userId);
        remoteCount = (res as List).length;
      }
    } catch (_) {}

    return math.max(localCount, remoteCount);
  }
}
