import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import 'package:master_activity_app/core/errors/errors.dart';
import '../../../domain/entities/achievement_quest.dart';
import '../../providers/achievement_providers.dart';
import '../../providers/user_profile_provider.dart';
import 'cozy_medal_badge.dart';

/// 📜 ลิ้นชักเหรียญรางวัลความสำเร็จ (Achievement Drawer Sheet)
/// ถอดรหัสเป๊ะ 1:1 จาก Prototype (.cabinet-drawer-sheet):
/// - พื้นหลังไม้ตู้สีครีมอบอุ่น (#EFE3D0) ขอบไม้หนา 4px #452E1E
/// - มือจับทองเหลืองด้านบน (Brass pull handle) กว้าง 80px สูง 12px
/// - ป้ายทองเหลืองสลักชื่อ "ตู้เหรียญรางวัลความสำเร็จ" พร้อมสกรู 4 มุม
/// - รายการการ์ดเควสต์แบบ Minimal Card (.drawer-quest-card):
///     - ซ้าย: แท่นวางเหรียญพร้อมฐานไม้สีแดงดินเผา (#A84D35)
///     - กลาง: ชื่อฉายา, คำอธิบายเป้าหมาย, แถบ Progress Bar ร่องไม้สีทอง (50/100)
///     - ขวา: ปุ่ม "กำลังใช้" / "ใช้ฉายา" / "ล็อกอยู่"
/// - ปุ่มด้านล่าง: "เลื่อนเก็บลิ้นชักตู้ไม้ ✕" สีน้ำตาลไม้เข้ม (#984E27)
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
        color: const Color(0xFFEFE3D0),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: const Color(0xFF452E1E), width: 4.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x662B1D16),
            blurRadius: 32,
            offset: Offset(0, -12),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),

          // 1. ด้ามจับทองเหลืองวินเทจด้านบนสุด (Drawer Brass Handle)
          Container(
            width: 80,
            height: 12,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFE89E), Color(0xFFD49B28), Color(0xFF8C550E)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF5C3308), width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  offset: Offset(0, 3),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: Color(0xFF5C3308),
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: const Color(0x665C3308),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: Color(0xFF5C3308),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // 2. ป้ายทองเหลืองสลักชื่อตู้พร้อมสกรู 4 มุม (.drawer-brass-plaque)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFDECA8), Color(0xFFE0A635), Color(0xFFA86B12)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF5C3308), width: 2.0),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xFF3E1E05),
                  offset: Offset(0, 3.5),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // สกรู 4 มุม
                Positioned(top: 0, left: 0, child: _buildPlaqueScrew()),
                Positioned(top: 0, right: 0, child: _buildPlaqueScrew()),
                Positioned(bottom: 0, left: 0, child: _buildPlaqueScrew()),
                Positioned(bottom: 0, right: 0, child: _buildPlaqueScrew()),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  child: Text(
                    'ตู้เหรียญรางวัลความสำเร็จ',
                    style: GoogleFonts.prompt(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF3D1C05),
                      letterSpacing: 0.3,
                      shadows: const [
                        Shadow(
                          color: Color(0x80FFFFFF),
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // 3. รายการเควสต์ทั้ง 3 สาย (Clean Minimalist List)
          Expanded(
            child: progressMapAsync.when(
              data: (progressMap) {
                return ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: quests.length,
                  separatorBuilder: (ctx, i) => const SizedBox(height: 10),
                  itemBuilder: (ctx, i) {
                    final quest = quests[i];
                    final currentVal = progressMap[quest.category] ?? 0;
                    return _PrototypeQuestCard(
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
                  AppErrorHandler.handle(err).message,
                  style: GoogleFonts.prompt(color: const Color(0xFF7A5B45)),
                ),
              ),
            ),
          ),

          // 4. ปุ่มเลื่อนเก็บลิ้นชักตู้ไม้ (.drawer-push-close-btn)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF984E27),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(
                      color: Color(0xFF45210E),
                      width: 2.5,
                    ),
                  ),
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.of(context).pop();
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'เลื่อนเก็บลิ้นชักตู้ไม้',
                      style: GoogleFonts.prompt(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.close_rounded, size: 16, color: Colors.white),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaqueScrew() {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        color: const Color(0xFF5C3308),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFFFE89E), width: 1.0),
      ),
    );
  }
}

/// 🎴 การ์ดภารกิจถอดแบบจาก Prototype 1:1 (.drawer-quest-card)
class _PrototypeQuestCard extends StatelessWidget {
  final AchievementQuest quest;
  final int currentValue;
  final List<String> unlockedIds;
  final String equippedTitle;
  final ValueChanged<String> onEquipTitle;

  const _PrototypeQuestCard({
    required this.quest,
    required this.currentValue,
    required this.unlockedIds,
    required this.equippedTitle,
    required this.onEquipTitle,
  });

  @override
  Widget build(BuildContext context) {
    final highestTier = quest.getHighestUnlockedTier(unlockedIds);
    final isUnlocked = highestTier != null;
    final nextReq = quest.getNextTierRequirement(unlockedIds);

    // ดึง Title และเป้าหมายตามโปรโตไทป์
    String displayTitle = '';
    String descText = '';
    int targetVal = 10;
    String unit = quest.category == 'streak'
        ? 'วัน'
        : (quest.category == 'todo' ? 'รายการ' : 'แผ่น');

    if (highestTier != null) {
      final highestReq = quest.tiers.firstWhere((t) => t.tier == highestTier);
      displayTitle = highestReq.title;
      if (nextReq != null) {
        targetVal = nextReq.targetValue;
        descText = 'ทำ${quest.baseTitle} สำเร็จแล้ว $currentValue $unit';
      } else {
        targetVal = highestReq.targetValue;
        descText = 'ทำ${quest.baseTitle} สำเร็จครบถ้วนแล้ว';
      }
    } else {
      displayTitle = nextReq?.title ?? quest.baseTitle;
      targetVal = nextReq?.targetValue ?? 10;
      descText = 'ทำ${quest.baseTitle} ไปแล้ว $currentValue $unit';
    }

    final isEquipped = isUnlocked && equippedTitle == displayTitle;
    final progressFraction = (currentValue / targetVal).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isUnlocked ? const Color(0xFFFFFDF9) : const Color(0xFFF2ECE1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked ? const Color(0xFF6E3B1C) : const Color(0xFF8D7362),
          width: 2.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFF522710),
            offset: Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          // 1. ซ้าย: แท่นวางเหรียญ (.card-medal-stage)
          SizedBox(
            width: 48,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CozyMedalBadge(
                  iconAsset: quest.iconAsset,
                  tier: highestTier,
                  isUnlocked: isUnlocked,
                  size: 44.0,
                  showBadgeBorder: false,
                ),
                Container(
                  width: 38,
                  height: 6,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFA84D35),
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: const Color(0xFF452E1E), width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFF452E1E),
                        offset: Offset(0, 1.5),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // 2. กลาง: ข้อมูลเควสต์ & Progress Bar (.card-quest-body)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  displayTitle,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.prompt(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF3E2010),
                  ),
                ),
                Text(
                  descText,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.prompt(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF6E4930),
                  ),
                ),
                const SizedBox(height: 4),

                // ร่อง Progress Bar ลายไม้ (.card-progress-channel)
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5D5C1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: const Color(0xFF633316),
                            width: 1.5,
                          ),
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
                                    colors: [Color(0xFFF9C846), Color(0xFFFFB703)],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$currentValue/$targetVal',
                      style: GoogleFonts.prompt(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF7D4925),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // 3. ขวา: ปุ่มแอคชั่น (.card-action-col)
          if (isEquipped)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFE58254), Color(0xFFC8693E)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF5A2E16), width: 2.0),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFF3A1C0B),
                    offset: Offset(0, 2.5),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Text(
                'กำลังใช้',
                style: GoogleFonts.prompt(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            )
          else if (isUnlocked)
            GestureDetector(
              onTap: () => onEquipTitle(displayTitle),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFDF9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF5A2E16), width: 2.0),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xFF3A1C0B),
                      offset: Offset(0, 2.5),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Text(
                  'ใช้ฉายา',
                  style: GoogleFonts.prompt(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF452E1E),
                  ),
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFEAE2D5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFA89885), width: 1.5),
              ),
              child: Text(
                'ล็อกอยู่',
                style: GoogleFonts.prompt(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF8C7864),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
