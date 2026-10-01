import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:master_activity_app/core/utils/app_assets.dart';
import '../../../domain/entities/achievement_quest.dart';

/// 🎨 สไตล์สีและแสงเงาสำหรับแต่ละระดับของเหรียญตรา
class MedalTierStyle {
  final String tierName;
  final List<Color> gradientColors;
  final Color borderColor;
  final Color shadowColor;

  const MedalTierStyle({
    required this.tierName,
    required this.gradientColors,
    required this.borderColor,
    required this.shadowColor,
  });

  static const Map<MedalTier, MedalTierStyle> styles = {
    MedalTier.bronze: MedalTierStyle(
      tierName: 'ทองแดง',
      gradientColors: [Color(0xFFE6A066), Color(0xFFB86B30)],
      borderColor: Color(0xFF8C5722),
      shadowColor: Color(0x408C5722),
    ),
    MedalTier.silver: MedalTierStyle(
      tierName: 'เงิน',
      gradientColors: [Color(0xFFF3F4F6), Color(0xFF9CA3AF)],
      borderColor: Color(0xFF4B5563),
      shadowColor: Color(0x404B5563),
    ),
    MedalTier.gold: MedalTierStyle(
      tierName: 'ทอง',
      gradientColors: [Color(0xFFFDE047), Color(0xFFD97706)],
      borderColor: Color(0xFFB45309),
      shadowColor: Color(0x40B45309),
    ),
    MedalTier.diamond: MedalTierStyle(
      tierName: 'เพชร',
      gradientColors: [Color(0xFFE0F2FE), Color(0xFF2563EB)],
      borderColor: Color(0xFF1E40AF),
      shadowColor: Color(0x401E40AF),
    ),
  };
}

/// 🏅 เหรียญรางวัลแบบลงสีไดนามิกผ่าน ShaderMask
/// กฎเหล็ก Zero Duplicate Asset Rule: ใช้แม่แบบ SVG เพียง 1 รูป แล้วย้อมสีด้วย ShaderMask ตาม Tier
class CozyMedalBadge extends StatelessWidget {
  final String iconAsset;
  final MedalTier? tier;
  final bool isUnlocked;
  final double size;
  final bool showBadgeBorder;

  const CozyMedalBadge({
    super.key,
    required this.iconAsset,
    this.tier,
    this.isUnlocked = true,
    this.size = 52.0,
    this.showBadgeBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!isUnlocked || tier == null) {
      // 🔒 กรณีเหรียญยังไม่ปลดล็อก: แสดง badge_locked.svg สีเทาโปร่งแสง
      return Container(
        width: size,
        height: size,
        decoration: showBadgeBorder
            ? BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF3E2C22).withValues(alpha: 0.15),
                border: Border.all(
                  color: const Color(0xFF8D7362).withValues(alpha: 0.4),
                  width: 2.0,
                ),
              )
            : null,
        child: Center(
          child: Opacity(
            opacity: 0.45,
            child: SvgPicture.asset(
              MedalAssets.lockedConst,
              width: size * 0.82,
              height: size * 0.82,
              fit: BoxFit.contain,
            ),
          ),
        ),
      );
    }

    // ✨ กรณีเหรียญปลดล็อกแล้ว: เรนเดอร์แม่แบบเหรียญ SVG พร้อมรายละเอียดครบถ้วน
    // พร้อมย้อมสีโลหะตามระดับ (Bronze/Silver/Gold/Diamond) โดยรักษารายละเอียดเส้นและสัญลักษณ์
    final style = MedalTierStyle.styles[tier!]!;

    Widget medalWidget = SvgPicture.asset(
      iconAsset,
      width: size * 0.88,
      height: size * 0.88,
      fit: BoxFit.contain,
    );

    // ย้อมสีตาม Tier โดยใช้ ColorFilter ที่ไม่ทำลายเส้นขอบและรูปสัญลักษณ์
    switch (tier!) {
      case MedalTier.silver:
        medalWidget = ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.33, 0.59, 0.11, 0, 35,
            0.33, 0.59, 0.11, 0, 35,
            0.33, 0.59, 0.11, 0, 42,
            0,    0,    0,    1, 0,
          ]),
          child: medalWidget,
        );
        break;
      case MedalTier.gold:
        medalWidget = ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            1.15, 0,    0,    0, 20,
            0,    1.08, 0,    0, 10,
            0,    0,    0.45, 0, 0,
            0,    0,    0,    1, 0,
          ]),
          child: medalWidget,
        );
        break;
      case MedalTier.diamond:
        medalWidget = ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.4, 0.2, 0.2, 0, 10,
            0.2, 0.7, 0.2, 0, 30,
            0.2, 0.3, 1.3, 0, 60,
            0,   0,   0,   1, 0,
          ]),
          child: medalWidget,
        );
        break;
      case MedalTier.bronze:
        // สีต้นฉบับของ SVG เป็นโทนทองแดง-ส้มอบอุ่น (Cozy Bronze) อยู่แล้ว
        break;
    }

    return Container(
      width: size,
      height: size,
      decoration: showBadgeBorder
          ? BoxDecoration(
              shape: BoxShape.circle,
              color: style.borderColor.withValues(alpha: 0.12),
              border: Border.all(
                color: style.borderColor,
                width: 2.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: style.shadowColor,
                  offset: const Offset(0, 3),
                  blurRadius: 6,
                ),
              ],
            )
          : null,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            medalWidget,
            // ประกายเงาสะท้อนโลหะเฉียงเบาๆ (Metallic Sheen)
            Positioned.fill(
              child: IgnorePointer(
                child: ClipOval(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: const Alignment(-0.8, -1.0),
                        end: const Alignment(0.8, 1.0),
                        stops: const [0.0, 0.25, 0.45, 1.0],
                        colors: [
                          Colors.white.withValues(alpha: 0.30),
                          Colors.white.withValues(alpha: 0.10),
                          Colors.transparent,
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
