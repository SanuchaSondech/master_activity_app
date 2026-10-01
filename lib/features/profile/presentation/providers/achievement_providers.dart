import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/routes.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../data/loaders/quest_definition_loader.dart';
import '../../domain/entities/achievement_quest.dart';
import '../../domain/services/achievement_progress_engine.dart';
import '../widgets/shared/achievement_celebration_dialog.dart';
import 'user_profile_provider.dart';

/// Provider โหลดรายการเควสต์จาก assets/quests/quests.json
final questDefinitionsProvider = FutureProvider<List<AchievementQuest>>((ref) async {
  return await QuestDefinitionLoader.loadAll();
});

/// Provider สำหรับ AchievementProgressEngine
final achievementProgressEngineProvider =
    Provider<AchievementProgressEngine>((ref) {
  final repo = ref.watch(userProfileRepositoryProvider);
  final asyncQuests = ref.watch(questDefinitionsProvider);
  final quests = asyncQuests.valueOrNull ?? QuestDefinitionLoader.fallbackQuests();
  return AchievementProgressEngine(
    userProfileRepository: repo,
    quests: quests,
  );
});

/// StreamController สำหรับส่งสัญญาณเมื่อมีการปลดล็อกความสำเร็จใหม่ (ใช้สำหรับโชว์ Modal ฉลองบน UI)
final achievementUnlockEventControllerProvider =
    Provider<StreamController<List<NewlyUnlockedAchievement>>>((ref) {
  final controller =
      StreamController<List<NewlyUnlockedAchievement>>.broadcast();
  ref.onDispose(() => controller.close());
  return controller;
});

/// Provider สำหรับตรวจจับและส่ง Trigger เควสต์เบื้องหลังแบบไม่บล็อก UI
class AchievementTriggerService {
  final Ref _ref;
  bool _isShowingDialog = false;
  final List<NewlyUnlockedAchievement> _dialogQueue = [];

  AchievementTriggerService(this._ref);

  /// เรียกตรวจเฉพาะหมวดหมู่ (เช่น 'todo' เมื่อกด Done บนปฏิทิน)
  /// ทำงานแบบ Background Asynchronous ปลอดภัย 100% ต่อ Frame Rate (120 FPS)
  void triggerCategoryEvaluation(String category) {
    unawaited(_runEvaluation(category: category));
  }

  /// เรียกตรวจทุกหมวดหมู่ (เช่น เมื่อเข้าหน้า Profile หรือซิงก์เสร็จ)
  void triggerAllEvaluation() {
    unawaited(_runEvaluation());
  }

  Future<void> _runEvaluation({String? category}) async {
    try {
      final user = _ref.read(currentUserProvider);
      final userId = user?.id ?? 'guest_user';
      final engine = _ref.read(achievementProgressEngineProvider);

      final List<NewlyUnlockedAchievement> newlyUnlocked;
      if (category != null) {
        newlyUnlocked = await engine.evaluateCategory(
          userId: userId,
          category: category,
        );
      } else {
        newlyUnlocked = await engine.evaluateAll(userId: userId);
      }

      if (newlyUnlocked.isNotEmpty) {
        // อัปเดต Profile Provider และคะแนนบน UI ทันที
        _ref.invalidate(userProfileProvider);
        _ref.invalidate(achievementProgressMapProvider);

        // ส่งเหตุการณ์ไปยัง Event Controller
        _ref
            .read(achievementUnlockEventControllerProvider)
            .add(newlyUnlocked);

        // แสดง Dialog เฉลิมฉลองบนหน้าจอ
        _showCelebrationDialogs(newlyUnlocked);
      }
    } catch (_) {
      // Background execution error handling - silent failure without UI crash
    }
  }

  void _showCelebrationDialogs(List<NewlyUnlockedAchievement> newlyUnlocked) {
    _dialogQueue.addAll(newlyUnlocked);
    if (_isShowingDialog) return;
    _isShowingDialog = true;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        while (_dialogQueue.isNotEmpty) {
          final unlock = _dialogQueue.removeAt(0);
          final currentCtx = rootNavigatorKey.currentContext;
          if (currentCtx == null || !currentCtx.mounted) {
            _dialogQueue.clear();
            break;
          }

          await showDialog<void>(
            context: currentCtx,
            barrierDismissible: true,
            builder: (dialogCtx) => AchievementCelebrationDialog(
              unlock: unlock,
              onDismiss: () => Navigator.of(dialogCtx).pop(),
              onEquipTitle: () {
                final title = unlock.requirement.title;
                if (title.isNotEmpty) {
                  _ref.read(userProfileProvider.notifier).updateProfile(
                    equippedTitle: title,
                  );
                }
                Navigator.of(dialogCtx).pop();
              },
            ),
          );
        }
      } catch (e) {
        debugPrint('⚠️ Error displaying achievement celebration dialog: $e');
      } finally {
        _isShowingDialog = false;
      }
    });
  }
}

/// Provider สำหรับ AchievementTriggerService
final achievementTriggerServiceProvider =
    Provider<AchievementTriggerService>((ref) {
  return AchievementTriggerService(ref);
});

/// FutureProvider ดึงแผนที่คะแนนความก้าวหน้าปัจจุบันของทุกหมวดหมู่
final achievementProgressMapProvider =
    FutureProvider.autoDispose<Map<String, int>>((ref) async {
  final user = ref.watch(currentUserProvider);
  final userId = user?.id ?? 'guest_user';
  final engine = ref.watch(achievementProgressEngineProvider);
  return await engine.fetchCurrentProgressMap(userId);
});

/// Provider รายการเควสต์ทั้งหมดในระบบ
final allQuestsProvider = Provider<List<AchievementQuest>>((ref) {
  final engine = ref.watch(achievementProgressEngineProvider);
  return engine.getAllQuests();
});
