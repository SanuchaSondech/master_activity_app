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
              width: size * 0.65,
              height: size * 0.65,
            ),
          ),
        ),
      );
    }

    // ✨ กรณีเหรียญปลดล็อกแล้ว: เรนเดอร์สีโลหะมันเงาตามระดับด้วย ShaderMask
    final style = MedalTierStyle.styles[tier!]!;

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
        child: ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: style.gradientColors,
            ).createShader(bounds);
          },
          child: SvgPicture.asset(
            iconAsset,
            width: size * 0.72,
            height: size * 0.72,
          ),
        ),
      ),
    );
  }
}
