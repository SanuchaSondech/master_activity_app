import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/utils/app_assets.dart';
import '../../../domain/entities/achievement_quest.dart';
import '../../providers/achievement_providers.dart';
import '../../providers/user_profile_provider.dart';
import 'cozy_medal_badge.dart';

/// 🏆 ตู้กระจกแสดงเหรียญรางวัลเกียรติยศ (Trophy Cabinet Showcase)
/// ออกแบบถอดแบบ 1:1 จาก Prototype (.glass-trophy-cabinet & .cabinet-glass-chamber)
/// - ด้านนอก: Section Headline อิสระ (ไอคอนถ้วยรางวัล + "ตู้เหรียญรางวัลความสำเร็จ")
/// - กรอบไม้สักสีอุ่น (#C8955A) ลายไม้ธรรมชาติ ขอบ 3px #2B1D16 รัศมี 16px
/// - ช่องกระจกด้านใน (#EFE3D0) ขอบ 2px #2B1D16 รัศมี 11px
/// - ประกายกระจกเฉียง (Glass sheen streak)
/// - เหรียญ 3 เหรียญบนแท่นฐานสีดินเผาแดง (#A84D35) ขอบ #2B1D16
/// - ด้ามจับลิ้นชักทองเหลืองแนวนอนวินเทจด้านล่าง พร้อมหมุดกลมซ้าย-ขวา (#E5A93C)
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
  bool _isCabinetPressed = false;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider).value;
    final unlockedIds = profile?.unlockedAchievements ?? const [];
    final quests = ref.watch(allQuestsProvider);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _isCabinetPressed = true),
      onTapUp: (_) => setState(() => _isCabinetPressed = false),
      onTapCancel: () => setState(() => _isCabinetPressed = false),
      onTap: () {
        HapticFeedback.lightImpact();
        widget.onOpenDrawer();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. หัวเรื่องส่วน Section Headline (ภายนอกตู้กระจก ตามสเปก Prototype)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                SvgPicture.asset(
                  IconAssets.trophyConst,
                  width: 20,
                  height: 20,
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF2B1D16),
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'ตู้เหรียญรางวัลความสำเร็จ',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.prompt(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF2B1D16),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. ตู้กระจกแสดงเหรียญสไตล์ไม้ธรรมชาติ (Glass Trophy Cabinet)
          AnimatedScale(
            scale: _isCabinetPressed ? 0.98 : 1.0,
            duration: const Duration(milliseconds: 100),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: const Color(0xFFC8955A),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF2B1D16), width: 3.0),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFF2B1D16),
                    offset: Offset(0, 3.5),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Column(
                children: [
                  // 🪟 ห้องกระจกด้านใน (Cabinet Glass Chamber)
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFE3D0),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: const Color(0xFF2B1D16), width: 2.0),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33452E1E),
                          offset: Offset(0, 2.5),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Stack(
                        children: [
                          // พื้นหลังลายไม้ตู้
                          Positioned.fill(
                            child: SvgPicture.asset(
                              TextureAssets.woodCabinetBackConst,
                              fit: BoxFit.cover,
                            ),
                          ),

                          // รายการเหรียญรางวัลบนแท่นวาง 3 สาย
                          Padding(
                            padding: const EdgeInsets.only(top: 10, bottom: 8),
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

                          // ประกายเงากระจกเฉียง (Glass Sheen Overlay)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: const Alignment(-0.8, -1.0),
                                    end: const Alignment(0.8, 1.0),
                                    stops: const [0.0, 0.25, 0.35, 1.0],
                                    colors: [
                                      Colors.white.withValues(alpha: 0.35),
                                      Colors.white.withValues(alpha: 0.15),
                                      Colors.white.withValues(alpha: 0.0),
                                      Colors.transparent,
                                    ],
                                  ),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.65),
                                    width: 1.0,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 5),

                  // 🚪 แถบด้ามจับลิ้นชักทองเหลืองแนวนอนวินเทจ (Vintage Brass Drawer Pull Handle)
                  SizedBox(
                    height: 9,
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // หมุดซ้าย
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5A93C),
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFF2B1D16), width: 1.5),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0xFF2B1D16),
                                  offset: Offset(0, 1),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                          ),
                          // บาร์ทองเหลือง
                          Container(
                            width: 100,
                            height: 4.5,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xFFFDE047), Color(0xFFD97706)],
                              ),
                              borderRadius: BorderRadius.circular(2),
                              border: Border.all(color: const Color(0xFF2B1D16), width: 1.2),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0xFF2B1D16),
                                  offset: Offset(0, 1),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                          ),
                          // หมุดขวา
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5A93C),
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFF2B1D16), width: 1.5),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0xFF2B1D16),
                                  offset: Offset(0, 1),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 🏛️ แท่นวางเหรียญพร้อมฐานรองไม้สีแดงดินเผา (Pedestal Base) ตามแบบเป๊ะ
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
          size: 50.0,
          showBadgeBorder: false, // ในตู้โชว์แสดงตัวเหรียญเปล่าๆ ตามโปรโตไทป์
        ),

        // ฐานรองแท่นสีแดงดินเผา (#A84D35) กว้าง 42px สูง 6px ขอบ 1.5px #2B1D16 รัศมี 3.5px
        Container(
          width: 42,
          height: 6,
          margin: const EdgeInsets.only(top: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFA84D35),
            borderRadius: BorderRadius.circular(3.5),
            border: Border.all(
              color: const Color(0xFF2B1D16),
              width: 1.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFF2B1D16),
                offset: Offset(0, 1.5),
                blurRadius: 0,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
