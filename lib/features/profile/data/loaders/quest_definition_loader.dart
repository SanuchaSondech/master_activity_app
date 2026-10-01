import 'dart:convert';
import 'package:flutter/services.dart';
import '../../domain/entities/achievement_quest.dart';

/// 📂 ตัวโหลดข้อมูลนิยามเควสต์ (Quest Definitions) จาก JSON ใน assets/quests/quests.json
class QuestDefinitionLoader {
  static const String questAssetPath = 'assets/quests/quests.json';

  /// โหลดเควสต์ทั้งหมดจากไฟล์ JSON
  static Future<List<AchievementQuest>> loadAll() async {
    try {
      final raw = await rootBundle.loadString(questAssetPath);
      final decoded = json.decode(raw);
      if (decoded is List) {
        return decoded
            .map((item) => AchievementQuest.fromMap(item as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return fallbackQuests();
  }

  /// นิยาม Fallback สำรองหากยังไม่ได้ bundle asset (เช่น ใน Isolated Unit Test)
  static List<AchievementQuest> fallbackQuests() {
    return const [
      AchievementQuest(
        id: 'todo_master',
        category: 'todo',
        baseTitle: 'ผู้พิชิตงาน To-Do',
        iconAsset: 'assets/svg/medals/medal_todo.svg',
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
      ),
      AchievementQuest(
        id: 'focus_champion',
        category: 'focus',
        baseTitle: 'ยอดสมาธิ & ไดอารี่',
        iconAsset: 'assets/svg/medals/medal_focus.svg',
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
      ),
      AchievementQuest(
        id: 'streak_legend',
        category: 'streak',
        baseTitle: 'ตำนานแห่งความสม่ำเสมอ',
        iconAsset: 'assets/svg/medals/medal_streak.svg',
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
      ),
    ];
  }
}
