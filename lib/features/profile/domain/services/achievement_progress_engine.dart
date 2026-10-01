import '../../data/loaders/quest_definition_loader.dart';
import '../entities/achievement_quest.dart';
import '../evaluators/focus_quest_evaluator.dart';
import '../evaluators/quest_track_evaluator.dart';
import '../evaluators/streak_quest_evaluator.dart';
import '../evaluators/todo_quest_evaluator.dart';
import '../repositories/user_profile_repository.dart';

/// 🎁 ผลลัพธ์จากการประเมินความสำเร็จที่มีการปลดล็อกใหม่
class NewlyUnlockedAchievement {
  final AchievementQuest quest;
  final QuestTierRequirement requirement;

  const NewlyUnlockedAchievement({
    required this.quest,
    required this.requirement,
  });

  String get achievementId => requirement.getTierId(quest.id);
  int get rewardExp => requirement.tier.rewardExp;
}

/// ⚙️ เครื่องมือประเมินและติดตามความก้าวหน้าระบบเควสต์ความสำเร็จ
/// ทำงานเบื้องหลัง 100% ไม่บล็อกเธรด UI
class AchievementProgressEngine {
  final UserProfileRepository userProfileRepository;
  final List<QuestTrackEvaluator> _evaluators;
  final List<AchievementQuest> _quests;

  AchievementProgressEngine({
    required this.userProfileRepository,
    List<QuestTrackEvaluator>? evaluators,
    List<AchievementQuest>? quests,
  })  : _evaluators = evaluators ??
            [
              TodoQuestEvaluator(),
              FocusQuestEvaluator(),
              StreakQuestEvaluator(),
            ],
        _quests = quests ?? QuestDefinitionLoader.fallbackQuests();

  /// ดึงรายการเควสต์ทั้งหมดที่มีในระบบ
  List<AchievementQuest> getAllQuests() {
    return _quests;
  }

  /// ดึงเควสต์เฉพาะหมวด
  AchievementQuest? getQuestByCategory(String category) {
    for (final q in _quests) {
      if (q.category == category) return q;
    }
    return null;
  }

  /// คำนวณความคืบหน้าปัจจุบันของแต่ละเควสต์สำหรับหน้าจอ Trophy Cabinet
  Future<Map<String, int>> fetchCurrentProgressMap(String userId) async {
    final Map<String, int> progress = {};
    for (final evaluator in _evaluators) {
      progress[evaluator.category] = await evaluator.getCurrentValue(userId);
    }
    return progress;
  }

  /// ตรวจสอบการปลดล็อกความสำเร็จเฉพาะหมวดหมู่ (เช่น เมื่อผู้ใช้ทำ todo เสร็จ ให้ตรวจเฉพาะ category 'todo')
  /// กฎเหล็ก: ได้แล้วได้เลย ไม่มีการขอคืน และไม่แจ้งเตือนซ้ำ
  Future<List<NewlyUnlockedAchievement>> evaluateCategory({
    required String userId,
    required String category,
  }) async {
    final profile = await userProfileRepository.getProfile(userId);
    final currentUnlocked = profile?.unlockedAchievements ?? const [];

    final evaluatorsToRun = _evaluators.where((e) => e.category == category);
    final List<NewlyUnlockedAchievement> results = [];

    for (final evaluator in evaluatorsToRun) {
      final quest = getQuestByCategory(evaluator.category);
      if (quest == null) continue;

      final newTiers = await evaluator.evaluateNewUnlocks(
        quest: quest,
        userId: userId,
        currentUnlockedIds: currentUnlocked,
      );

      for (final tier in newTiers) {
        results.add(
          NewlyUnlockedAchievement(
            quest: quest,
            requirement: tier,
          ),
        );
      }
    }

    if (results.isNotEmpty) {
      await _persistUnlockedAchievements(userId, results);
    }

    return results;
  }

  /// ตรวจสอบทุกหมวดหมู่พร้อมกัน (เช่น ตอนเข้าหน้า Profile หรือเมื่อซิงก์ข้อมูลเสร็จ)
  Future<List<NewlyUnlockedAchievement>> evaluateAll({
    required String userId,
  }) async {
    final profile = await userProfileRepository.getProfile(userId);
    final currentUnlocked = profile?.unlockedAchievements ?? const [];

    final List<NewlyUnlockedAchievement> results = [];

    for (final evaluator in _evaluators) {
      final quest = getQuestByCategory(evaluator.category);
      if (quest == null) continue;

      final newTiers = await evaluator.evaluateNewUnlocks(
        quest: quest,
        userId: userId,
        currentUnlockedIds: currentUnlocked,
      );

      for (final tier in newTiers) {
        results.add(
          NewlyUnlockedAchievement(
            quest: quest,
            requirement: tier,
          ),
        );
      }
    }

    if (results.isNotEmpty) {
      await _persistUnlockedAchievements(userId, results);
    }

    return results;
  }

  Future<void> _persistUnlockedAchievements(
    String userId,
    List<NewlyUnlockedAchievement> results,
  ) async {
    final newlyUnlockedIds = results.map((r) => r.achievementId).toList();
    final totalAddedExp = results.fold<int>(0, (sum, r) => sum + r.rewardExp);

    await userProfileRepository.unlockAchievements(
      userId: userId,
      newlyUnlockedIds: newlyUnlockedIds,
      addedExp: totalAddedExp,
    );
  }
}
