import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/features/profile/data/models/user_profile_dto.dart';
import 'package:master_activity_app/features/profile/domain/entities/achievement_quest.dart';
import 'package:master_activity_app/features/profile/domain/entities/user_profile.dart';
import 'package:master_activity_app/features/profile/domain/evaluators/quest_track_evaluator.dart';
import 'package:master_activity_app/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:master_activity_app/features/profile/domain/services/achievement_progress_engine.dart';

class MockUserProfileRepository implements UserProfileRepository {
  UserProfile? profile;

  @override
  Future<UserProfile?> getProfile(String userId) async => profile;

  @override
  Future<void> saveProfile(UserProfile newProfile) async {
    profile = newProfile;
  }

  @override
  Future<UserProfile> unlockAchievements({
    required String userId,
    required List<String> newlyUnlockedIds,
    required int addedExp,
  }) async {
    final current = profile ?? UserProfile.initial(userId);
    final set = Set<String>.from(current.unlockedAchievements)
      ..addAll(newlyUnlockedIds);
    final newExp = current.currentExp + addedExp;
    final newLevel = (newExp ~/ 100) + 1;
    final updated = current.copyWith(
      currentExp: newExp,
      currentLevel: newLevel,
      unlockedAchievements: set.toList(),
    );
    profile = updated;
    return updated;
  }

  @override
  Stream<UserProfile> watchProfile(String userId) {
    throw UnimplementedError();
  }

  @override
  void clearCache() {
    profile = null;
  }
}

const mockQuest = AchievementQuest(
  id: 'mock_todo_quest',
  category: 'mock_todo',
  baseTitle: 'Mock Todo',
  iconAsset: 'assets/svg/medals/medal_todo.svg',
  tiers: [
    QuestTierRequirement(
      tier: MedalTier.bronze,
      targetValue: 10,
      title: 'Bronze Tier',
      description: 'Finish 10 items',
    ),
    QuestTierRequirement(
      tier: MedalTier.silver,
      targetValue: 50,
      title: 'Silver Tier',
      description: 'Finish 50 items',
    ),
  ],
);

class MockQuestEvaluator extends QuestTrackEvaluator {
  int value = 0;

  @override
  String get category => 'mock_todo';

  @override
  Future<int> getCurrentValue(String userId) async => value;
}

void main() {
  group('UserProfileDto & Domain Entity Tests', () {
    test('UserProfileDto serialization toMap and fromMap works seamlessly', () {
      final now = DateTime.now();
      final entity = UserProfile(
        id: 'u123',
        displayName: 'สมชาย นักพัฒนา',
        avatarUrl: 'https://example.com/avatar.png',
        birthday: DateTime(1995, 5, 20),
        equippedTitle: 'จอมเวทกาลเวลา',
        currentLevel: 5,
        currentExp: 450,
        unlockedAchievements: const ['todo_master_bronze', 'streak_legend_bronze'],
        createdAt: now,
        updatedAt: now,
      );

      final dto = UserProfileDto.fromDomain(entity);
      final map = dto.toMap();

      expect(map['id'], 'u123');
      expect(map['display_name'], 'สมชาย นักพัฒนา');
      expect(map['birthday'], '1995-05-20');
      expect(map['equipped_title'], 'จอมเวทกาลเวลา');
      expect(map['current_level'], 5);
      expect(map['current_exp'], 450);

      final restoredDto = UserProfileDto.fromMap(map);
      final restoredEntity = restoredDto.toDomain();

      expect(restoredEntity.id, entity.id);
      expect(restoredEntity.displayName, entity.displayName);
      expect(restoredEntity.birthday, DateTime(1995, 5, 20));
      expect(restoredEntity.unlockedAchievements, entity.unlockedAchievements);
      expect(restoredEntity.hasUnlocked('todo_master_bronze'), isTrue);
      expect(restoredEntity.hasUnlocked('todo_master_gold'), isFalse);
    });

    test('UserProfileDto toSupabaseMap serializes unlocked_achievements, level and exp correctly', () {
      final now = DateTime.now();
      final entity = UserProfile(
        id: 'u123',
        displayName: 'นักผจญภัย',
        avatarUrl: 'https://example.com/avatar.png',
        birthday: DateTime(2000, 1, 1),
        equippedTitle: 'ผู้เริ่มต้น',
        currentLevel: 2,
        currentExp: 150,
        unlockedAchievements: const ['todo_quest_bronze', 'streak_quest_silver'],
        createdAt: now,
        updatedAt: now,
      );

      final dto = UserProfileDto.fromDomain(entity);
      final supabaseMap = dto.toSupabaseMap();

      expect(supabaseMap['id'], 'u123');
      expect(supabaseMap['display_name'], 'นักผจญภัย');
      expect(supabaseMap['equipped_title'], 'ผู้เริ่มต้น');
      expect(supabaseMap['current_level'], 2);
      expect(supabaseMap['current_exp'], 150);
      expect(supabaseMap['unlocked_achievements'], ['todo_quest_bronze', 'streak_quest_silver']);
      expect(supabaseMap['birthday'], '2000-01-01');
    });
  });

  group('AchievementProgressEngine & Gamification Business Logic', () {
    test('Awards medals when threshold is met and calculates EXP/Level properly', () async {
      final repo = MockUserProfileRepository();
      repo.profile = UserProfile.initial('user_1');

      final evaluator = MockQuestEvaluator();
      final engine = AchievementProgressEngine(
        userProfileRepository: repo,
        evaluators: [evaluator],
        quests: [mockQuest],
      );

      // ครั้งที่ 1: ค่าปัจจุบันยังไม่ถึง 10 -> ยังไม่ปลดล็อก
      evaluator.value = 5;
      var newUnlocks = await engine.evaluateCategory(userId: 'user_1', category: 'mock_todo');
      expect(newUnlocks, isEmpty);
      expect(repo.profile?.unlockedAchievements, isEmpty);

      // ครั้งที่ 2: ค่าปัจจุบันถึง 12 (เกินเกณฑ์ Bronze 10) -> ปลดล็อก Bronze สำเร็จ ได้รับ EXP 10
      evaluator.value = 12;
      newUnlocks = await engine.evaluateCategory(userId: 'user_1', category: 'mock_todo');
      expect(newUnlocks.length, 1);
      expect(newUnlocks.first.achievementId, 'mock_todo_quest_bronze');
      expect(repo.profile?.hasUnlocked('mock_todo_quest_bronze'), isTrue);
      expect(repo.profile?.currentExp, 10);

      // ครั้งที่ 3: กฎเหล็ก "ได้แล้วได้เลย ไม่มีขอคืน และไม่แจกซ้ำ"
      // ค่าลดลงเหลือ 8 (เช่น ผู้ใช้ยกเลิก To-Do) -> เหรียญต้องยังอยู่ และไม่มีการแจกซ้ำ
      evaluator.value = 8;
      newUnlocks = await engine.evaluateCategory(userId: 'user_1', category: 'mock_todo');
      expect(newUnlocks, isEmpty);
      expect(repo.profile?.hasUnlocked('mock_todo_quest_bronze'), isTrue);
      expect(repo.profile?.currentExp, 10); // ไม่โดนหัก EXP

      // ครั้งที่ 4: ค่าพุ่งไป 55 -> ปลดล็อก Silver ได้รับ EXP 25 เพิ่ม (รวมเป็น 35)
      evaluator.value = 55;
      newUnlocks = await engine.evaluateCategory(userId: 'user_1', category: 'mock_todo');
      expect(newUnlocks.length, 1);
      expect(newUnlocks.first.achievementId, 'mock_todo_quest_silver');
      expect(repo.profile?.hasUnlocked('mock_todo_quest_silver'), isTrue);
      expect(repo.profile?.currentExp, 35);
    });
  });
}
