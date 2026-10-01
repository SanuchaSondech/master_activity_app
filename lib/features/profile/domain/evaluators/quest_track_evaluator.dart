import '../entities/achievement_quest.dart';

/// 🧠 Strategy Interface สำหรับผู้ตรวจวัดความสำเร็จแยกตามหมวดหมู่
/// สถาปัตยกรรม Open-Closed Principle รองรับการเพิ่มหมวดหมู่ใหม่ (เช่น Habit, Diary, Expense) ได้ทันที
abstract class QuestTrackEvaluator {
  /// หมวดหมู่ที่ตัวประเมินนี้รับผิดชอบ (เช่น 'todo', 'focus', 'streak')
  String get category;

  /// ดึงข้อมูลสเปกเควสต์ประจำหมวดนี้
  AchievementQuest get quest;

  /// คำนวณค่าตัวเลขสถิติปัจจุบันของผู้ใช้จากระบบ (เช่น จำนวนงานที่เสร็จ, จำนวนนาทีโฟกัส)
  Future<int> getCurrentValue(String userId);

  /// ตรวจสอบหาเหรียญรางวัลใหม่ที่ถึงเกณฑ์แล้วแต่ผู้ใช้ยังไม่เคยได้รับ
  /// คืนค่ารายการ `QuestTierRequirement` ที่ปลดล็อกใหม่
  Future<List<QuestTierRequirement>> evaluateNewUnlocks({
    required String userId,
    required List<String> currentUnlockedIds,
  }) async {
    final int value = await getCurrentValue(userId);
    final List<QuestTierRequirement> newlyUnlocked = [];

    for (final tierReq in quest.tiers) {
      final tierId = tierReq.getTierId(quest.id);
      // กฎเหล็ก: ได้แล้วได้เลย ไม่มีการแจกซ้ำ
      if (!currentUnlockedIds.contains(tierId)) {
        if (value >= tierReq.targetValue) {
          newlyUnlocked.add(tierReq);
        }
      }
    }

    return newlyUnlocked;
  }
}
