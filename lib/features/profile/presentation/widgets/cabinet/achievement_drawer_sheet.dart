import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../../../domain/entities/achievement_quest.dart';
import '../../providers/achievement_providers.dart';
import '../../providers/user_profile_provider.dart';
import 'cozy_medal_badge.dart';

/// 📜 ลิ้นชักเหรียญรางวัลบุผ้ากำมะหยี่ (Achievement Drawer Sheet)
/// เลื่อนขึ้นมาจากด้านล่าง แสดงเควสต์ทั้ง 3 สาย และปุ่มสวมใส่ฉายาเรียลไทม์ 0ms
class AchievementDrawerSheet extends ConsumerWidget {
  const AchievementDrawerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final profile = ref.watch(userProfileProvider).value;
    final quests = ref.watch(allQuestsProvider);
    final progressMapAsync = ref.watch(achievementProgressMapProvider);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF2E1A11), // สีถาดกำมะหยี่โทนเข้ม
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: colors.woodDark, width: 2.8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 20,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        children: [
          // 🚪 ขอบด้ามจับและป้ายทองเหลืองสลักชื่อลิ้นชัก
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            decoration: BoxDecoration(
              color: const Color(0xFF3F2518),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
              border: Border(
                bottom: BorderSide(color: colors.woodDark, width: 2.0),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // สกรูทองเหลืองซ้าย
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFFDE047),
                  ),
                ),
                const SizedBox(width: 10),
                Icon(Icons.military_tech_rounded,
                    color: colors.accent, size: 20),
                const SizedBox(width: 8),
                Text(
                  'ตู้เหรียญรางวัลความสำเร็จ',
                  style: GoogleFonts.prompt(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
                // สกรูทองเหลืองขวา
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFFDE047),
                  ),
                ),
              ],
            ),
          ),

          // 📜 รายการเควสต์ทั้ง 3 สาย (Scrollable Tray)
          Expanded(
            child: progressMapAsync.when(
              data: (progressMap) {
                return ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: quests.length,
                  separatorBuilder: (ctx, i) => const SizedBox(height: 16),
                  itemBuilder: (ctx, i) {
                    final quest = quests[i];
                    final currentVal = progressMap[quest.category] ?? 0;
                    return _QuestCard(
                      quest: quest,
                      currentValue: currentVal,
                      unlockedIds: profile?.unlockedAchievements ?? const [],
                      equippedTitle: profile?.equippedTitle ?? '',
                      onEquipTitle: (title) async {
                        HapticFeedback.mediumImpact();
                        await ref
                            .read(userProfileProvider.notifier)
                            .updateProfile(equippedTitle: title);
                      },
                    );
                  },
                );
              },
              loading: () => Center(
                child: CircularProgressIndicator(color: colors.accent),
              ),
              error: (err, _) => Center(
                child: Text(
                  'ไม่สามารถดึงข้อมูลความคืบหน้าได้: $err',
                  style: GoogleFonts.prompt(color: Colors.white70),
                ),
              ),
            ),
          ),

          // ❌ ปุ่มเลื่อนเก็บลิ้นชัก (Push Close Button)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF452E1E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: const Color(0xFF6B472E),
                      width: 1.5,
                    ),
                  ),
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.of(context).pop();
                },
                child: Text(
                  'เลื่อนเก็บลิ้นชักตู้ไม้ ✕',
                  style: GoogleFonts.prompt(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 🎴 การ์ดภารกิจในลิ้นชัก
class _QuestCard extends StatelessWidget {
  final AchievementQuest quest;
  final int currentValue;
  final List<String> unlockedIds;
  final String equippedTitle;
  final ValueChanged<String> onEquipTitle;

  const _QuestCard({
    required this.quest,
    required this.currentValue,
    required this.unlockedIds,
    required this.equippedTitle,
    required this.onEquipTitle,
  });

  @override
  Widget build(BuildContext context) {
    final nextReq = quest.getNextTierRequirement(unlockedIds);
    final targetVal = nextReq?.targetValue ?? currentValue;
    final progressFraction = quest.calculateProgress(currentValue, unlockedIds);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF382316),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF5A3922), width: 1.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ชื่อเควสต์และค่าความคืบหน้า
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                quest.baseTitle,
                style: GoogleFonts.prompt(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Text(
                '$currentValue / $targetVal',
                style: GoogleFonts.prompt(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFFDE047),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // แถบ Progress Bar
          Container(
            height: 8,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF22140D),
              borderRadius: BorderRadius.circular(4),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: progressFraction,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFFDE047), Color(0xFFD97706)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // แถวเหรียญตราทั้ง 4 ระดับ (Bronze, Silver, Gold, Diamond)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: quest.tiers.map((tierReq) {
              final tierId = tierReq.getTierId(quest.id);
              final isTierUnlocked = unlockedIds.contains(tierId);
              final isCurrentEquipped = equippedTitle == tierReq.title;

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CozyMedalBadge(
                    iconAsset: quest.iconAsset,
                    tier: tierReq.tier,
                    isUnlocked: isTierUnlocked,
                    size: 44.0,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tierReq.tier.labelTh,
                    style: GoogleFonts.prompt(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isTierUnlocked ? Colors.white : Colors.white38,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // ปุ่มสวมใส่ฉายา
                  if (isTierUnlocked)
                    InkWell(
                      onTap: isCurrentEquipped
                          ? null
                          : () => onEquipTitle(tierReq.title),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isCurrentEquipped
                              ? const Color(0xFF166534)
                              : const Color(0xFF8B5E3C),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isCurrentEquipped
                                ? const Color(0xFF4ADE80)
                                : const Color(0xFFB45309),
                            width: 1.0,
                          ),
                        ),
                        child: Text(
                          isCurrentEquipped ? 'ใช้งานอยู่' : 'ใช้ฉายา',
                          style: GoogleFonts.prompt(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    )
                  else
                    Text(
                      '${tierReq.targetValue}',
                      style: GoogleFonts.prompt(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: Colors.white30,
                      ),
                    ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
