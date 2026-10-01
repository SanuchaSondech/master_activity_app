import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/theme.dart' hide TextureAssets;
import 'package:master_activity_app/core/utils/app_assets.dart';
import '../../../domain/entities/achievement_quest.dart';
import '../../providers/achievement_providers.dart';
import '../../providers/user_profile_provider.dart';
import 'cozy_medal_badge.dart';

/// 🏆 ตู้กระจกแสดงเหรียญรางวัลเกียรติยศ (Trophy Cabinet Showcase)
/// หน้าต่างกระจกใสไร้รอยต่อผืนเดียว พร้อมแท่นวางเหรียญ 3 หมวดหมู่ และมือจับลิ้นชักทองเหลือง
class TrophyCabinetShowcase extends ConsumerStatefulWidget {
  final VoidCallback onOpenDrawer;

  const TrophyCabinetShowcase({
    super.key,
    required this.onOpenDrawer,
  });

  @override
  ConsumerState<TrophyCabinetShowcase> createState() =>
      _TrophyCabinetShowcaseState();
}

class _TrophyCabinetShowcaseState extends ConsumerState<TrophyCabinetShowcase> {
  bool _isHandlePressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final profile = ref.watch(userProfileProvider).value;
    final unlockedIds = profile?.unlockedAchievements ?? const [];
    final quests = ref.watch(allQuestsProvider);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF382316),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.woodDark, width: 2.8),
        boxShadow: [
          BoxShadow(
            color: colors.woodDark.withValues(alpha: 0.4),
            offset: const Offset(0, 5),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 🪵 แถบหัวเรื่องตู้โชว์พร้อมป้ายสลัก
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Icon(
                  Icons.military_tech_rounded,
                  color: colors.accent,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'ตู้สะสมเหรียญเกียรติยศ',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.prompt(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${unlockedIds.length} ตรา',
                  style: GoogleFonts.prompt(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.accent,
                  ),
                ),
              ],
            ),
          ),

          // 🪟 หน้าต่างกระจกใสไร้รอยต่อ (Seamless Crystal Clear Glass Showcase)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  // 1. พื้นหลังลายไม้ตู้
                  Positioned.fill(
                    child: SvgPicture.asset(
                      TextureAssets.woodCabinetBackConst,
                      fit: BoxFit.cover,
                    ),
                  ),

                  // 2. แท่นวางเหรียญทั้ง 3 แท่น
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 18,
                      horizontal: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: quests.map((quest) {
                        final highestTier =
                            quest.getHighestUnlockedTier(unlockedIds);
                        final isUnlocked = highestTier != null;

                        return _MedalPedestal(
                          quest: quest,
                          highestTier: highestTier,
                          isUnlocked: isUnlocked,
                        );
                      }).toList(),
                    ),
                  ),

                  // 3. ประกายแสงสะท้อนบนผิวกระจกเฉียง (Glass Sheen Streak)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: const Alignment(-1.0, -1.0),
                            end: const Alignment(1.0, 1.0),
                            stops: const [0.0, 0.35, 0.45, 1.0],
                            colors: [
                              Colors.white.withValues(alpha: 0.16),
                              Colors.white.withValues(alpha: 0.08),
                              Colors.white.withValues(alpha: 0.0),
                              Colors.transparent,
                            ],
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.15),
                            width: 1.0,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          // 🚪 มือจับลิ้นชักทองเหลืองแนวยาว (Brass Drawer Pull Handle)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isHandlePressed = true),
              onTapUp: (_) => setState(() => _isHandlePressed = false),
              onTapCancel: () => setState(() => _isHandlePressed = false),
              onTap: () {
                HapticFeedback.lightImpact();
                widget.onOpenDrawer();
              },
              child: AnimatedScale(
                scale: _isHandlePressed ? 0.96 : 1.0,
                duration: const Duration(milliseconds: 100),
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF8B5E3C), Color(0xFF5D3A1A)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colors.woodDark,
                      width: 1.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors.woodDark.withValues(alpha: 0.3),
                        offset: const Offset(0, 2),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // หมุดทองเหลืองซ้าย
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFFDE047),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.table_restaurant_rounded,
                        size: 16,
                        color: colors.accent,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'เปิดลิ้นชักเหรียญรางวัล',
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.prompt(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // หมุดทองเหลืองขวา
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 🏛️ แท่นวางเหรียญพร้อมฐานรองไม้
class _MedalPedestal extends StatelessWidget {
  final AchievementQuest quest;
  final MedalTier? highestTier;
  final bool isUnlocked;

  const _MedalPedestal({
    required this.quest,
    required this.highestTier,
    required this.isUnlocked,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // เหรียญไดนามิก
        CozyMedalBadge(
          iconAsset: quest.iconAsset,
          tier: highestTier,
          isUnlocked: isUnlocked,
          size: 58.0,
        ),
        const SizedBox(height: 6),

        // ฐานรองไม้ครึ่งวงรี (Wooden Pedestal Base)
        Container(
          width: 54,
          height: 10,
          decoration: BoxDecoration(
            color: const Color(0xFF2C1910),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: const Color(0xFF5D3A1A),
              width: 1.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x60000000),
                offset: Offset(0, 2),
                blurRadius: 4,
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),

        // ชื่อหมวดหมู่
        Text(
          quest.baseTitle,
          textAlign: TextAlign.center,
          style: GoogleFonts.prompt(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }
}
