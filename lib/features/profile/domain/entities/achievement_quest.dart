import 'package:flutter/foundation.dart';

/// 🏅 ระดับของเหรียญตราความสำเร็จ
enum MedalTier {
  bronze('ทองแดง', 'Bronze', 10),
  silver('เงิน', 'Silver', 25),
  gold('ทอง', 'Gold', 50),
  diamond('เพชร', 'Diamond', 100);

  final String labelTh;
  final String labelEn;
  final int rewardExp;

  const MedalTier(this.labelTh, this.labelEn, this.rewardExp);
}

/// 🎯 ข้อมูลเงื่อนไขในแต่ละระดับของภารกิจ
@immutable
class QuestTierRequirement {
  final MedalTier tier;
  final int targetValue;
  final String title;
  final String description;

  const QuestTierRequirement({
    required this.tier,
    required this.targetValue,
    required this.title,
    required this.description,
  });

  /// ID เฉพาะของเหรียญรางวัลในระดับนี้ เช่น 'todo_master_bronze'
  String getTierId(String questId) => '${questId}_${tier.name}';
}

/// 📜 โครงสร้างข้อมูลเควสต์ความสำเร็จ (Achievement Quest)
@immutable
class AchievementQuest {
  final String id;
  final String category; // 'todo', 'focus', 'streak', etc.
  final String baseTitle;
  final String iconAsset;
  final List<QuestTierRequirement> tiers;

  const AchievementQuest({
    required this.id,
    required this.category,
    required this.baseTitle,
    required this.iconAsset,
    required this.tiers,
  });

  /// คำนวณเหรียญระดับสูงสุดที่ปลดล็อกแล้ว โดยอิงจากรายการ unlockedAchievements ของผู้ใช้
  MedalTier? getHighestUnlockedTier(List<String> unlockedAchievements) {
    MedalTier? highest;
    for (final tierReq in tiers) {
      if (unlockedAchievements.contains(tierReq.getTierId(id))) {
        if (highest == null || tierReq.tier.index > highest.index) {
          highest = tierReq.tier;
        }
      }
    }
    return highest;
  }

  /// ค้นหา Requirement ถัดไปที่ยังไม่ปลดล็อก
  QuestTierRequirement? getNextTierRequirement(List<String> unlockedAchievements) {
    for (final tierReq in tiers) {
      if (!unlockedAchievements.contains(tierReq.getTierId(id))) {
        return tierReq;
      }
    }
    return null; // ปลดล็อกครบทุกระดับแล้ว (Max Level)
  }

  /// คำนวณความคืบหน้าระหว่าง 0.0 ถึง 1.0 ของเป้าหมายระดับถัดไป
  double calculateProgress(int currentValue, List<String> unlockedAchievements) {
    final nextReq = getNextTierRequirement(unlockedAchievements);
    if (nextReq == null) return 1.0;
    if (nextReq.targetValue <= 0) return 1.0;
    return (currentValue / nextReq.targetValue).clamp(0.0, 1.0);
  }
}
