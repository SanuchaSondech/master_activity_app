import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/features/profile/domain/entities/achievement_quest.dart';
import 'package:master_activity_app/features/profile/domain/entities/user_profile.dart';
import 'package:master_activity_app/features/profile/domain/services/achievement_progress_engine.dart';
import 'package:master_activity_app/features/profile/presentation/providers/achievement_providers.dart';
import 'package:master_activity_app/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:master_activity_app/features/profile/presentation/widgets/cabinet/cozy_medal_badge.dart';
import 'package:master_activity_app/features/profile/presentation/widgets/cabinet/trophy_cabinet_showcase.dart';
import 'package:master_activity_app/features/profile/presentation/widgets/shared/achievement_celebration_dialog.dart';

void main() {
  testWidgets('CozyMedalBadge renders unlocked tier badge properly',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CozyMedalBadge(
            iconAsset: 'assets/svg/medals/medal_todo.svg',
            tier: MedalTier.gold,
            isUnlocked: true,
          ),
        ),
      ),
    );

    expect(find.byType(CozyMedalBadge), findsOneWidget);
  });

  testWidgets('TrophyCabinetShowcase renders title and triggers drawer callback',
      (WidgetTester tester) async {
    bool drawerOpened = false;

    final testProfile = UserProfile(
      id: 'test_user_cabinet',
      displayName: 'นักสะสมเหรียญ',
      equippedTitle: 'ยอดนักจัดการเวลา',
      unlockedAchievements: const ['todo_master_bronze'],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userProfileProvider.overrideWith(() => _MockUserProfileNotifier(testProfile)),
          allQuestsProvider.overrideWithValue([
            const AchievementQuest(
              id: 'todo_master',
              category: 'todo',
              baseTitle: 'ผู้พิชิตงาน To-Do',
              iconAsset: 'assets/svg/medals/medal_todo.svg',
              tiers: [
                QuestTierRequirement(
                  tier: MedalTier.bronze,
                  targetValue: 10,
                  title: 'ผู้เริ่มต้นจัดการ',
                  description: 'ทำ 10 รายการ',
                ),
              ],
            ),
          ]),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: TrophyCabinetShowcase(
              onOpenDrawer: () {
                drawerOpened = true;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ตู้สะสมเหรียญเกียรติยศ'), findsOneWidget);
    expect(find.text('1 ตรา'), findsOneWidget);
    expect(find.text('เปิดลิ้นชักเหรียญรางวัล'), findsOneWidget);

    await tester.tap(find.text('เปิดลิ้นชักเหรียญรางวัล'));
    await tester.pumpAndSettle();

    expect(drawerOpened, isTrue);
  });

  testWidgets('AchievementCelebrationDialog displays newly unlocked achievement and equip button',
      (WidgetTester tester) async {
    bool equipped = false;
    bool dismissed = false;

    const testUnlock = NewlyUnlockedAchievement(
      quest: AchievementQuest(
        id: 'todo_master',
        category: 'todo',
        baseTitle: 'ผู้พิชิตงาน To-Do',
        iconAsset: 'assets/svg/medals/medal_todo.svg',
        tiers: [
          QuestTierRequirement(
            tier: MedalTier.gold,
            targetValue: 100,
            title: 'ปรมาจารย์แห่งความสำเร็จ',
            description: 'ทำรายการ To-Do สำเร็จครบ 100 รายการ',
          ),
        ],
      ),
      requirement: QuestTierRequirement(
        tier: MedalTier.gold,
        targetValue: 100,
        title: 'ปรมาจารย์แห่งความสำเร็จ',
        description: 'ทำรายการ To-Do สำเร็จครบ 100 รายการ',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AchievementCelebrationDialog(
            unlock: testUnlock,
            onEquipTitle: () => equipped = true,
            onDismiss: () => dismissed = true,
          ),
        ),
      ),
    );

    expect(find.text('🎉 ปลดล็อกความสำเร็จใหม่!'), findsOneWidget);
    expect(find.text('ปรมาจารย์แห่งความสำเร็จ'), findsOneWidget);
    expect(find.text('ใช้ฉายานี้เลย'), findsOneWidget);

    await tester.tap(find.text('ใช้ฉายานี้เลย'));
    expect(equipped, isTrue);

    await tester.tap(find.text('ไว้ภายหลัง'));
    expect(dismissed, isTrue);
  });
}

class _MockUserProfileNotifier extends UserProfileNotifier {
  final UserProfile _initial;
  _MockUserProfileNotifier(this._initial);

  @override
  Future<UserProfile?> build() async => _initial;
}
