import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../../../domain/services/achievement_progress_engine.dart';
import '../cabinet/cozy_medal_badge.dart';

/// 🎉 ป๊อปอัปเฉลิมฉลองเมื่อปลดล็อกความสำเร็จใหม่ (Achievement Celebration Dialog)
/// ปรากฏขึ้นอย่างนุ่มนวล พร้อมแสงดาวระยิบระยับ และปุ่ม "สวมใส่ฉายานี้เลย" (0ms Optimistic UI)
class AchievementCelebrationDialog extends StatelessWidget {
  final NewlyUnlockedAchievement unlock;
  final VoidCallback onEquipTitle;
  final VoidCallback onDismiss;

  const AchievementCelebrationDialog({
    super.key,
    required this.unlock,
    required this.onEquipTitle,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final quest = unlock.quest;
    final req = unlock.requirement;

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.86,
          constraints: const BoxConstraints(maxWidth: 360),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.woodDark, width: 2.8),
            boxShadow: [
              BoxShadow(
                color: colors.woodDark.withValues(alpha: 0.45),
                offset: const Offset(0, 10),
                blurRadius: 20,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 🌟 ประกายดาวฉลอง
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, color: colors.accent, size: 22),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      '🎉 ปลดล็อกความสำเร็จใหม่!',
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.prompt(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: colors.woodDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.star_rounded, color: colors.accent, size: 22),
                ],
              ),
              const SizedBox(height: 16),

              // 🏅 แสดงเหรียญเกียรติยศขนาดใหญ่พร้อม ShaderMask สีเงาตามระดับ
              CozyMedalBadge(
                iconAsset: quest.iconAsset,
                tier: req.tier,
                isUnlocked: true,
                size: 76.0,
              ),
              const SizedBox(height: 12),

              // 🏷️ ชื่อฉายาและรายละเอียด
              Text(
                req.title,
                textAlign: TextAlign.center,
                style: GoogleFonts.prompt(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: colors.woodDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                req.description,
                textAlign: TextAlign.center,
                style: GoogleFonts.prompt(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colors.woodDark.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: 8),

              // ป้ายรางวัล EXP
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.butterToast,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: colors.woodDark.withValues(alpha: 0.5),
                    width: 1.2,
                  ),
                ),
                child: Text(
                  '+${req.tier.rewardExp} EXP (${req.tier.labelTh})',
                  style: GoogleFonts.prompt(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: colors.woodDark,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 🔘 ปุ่มสวมใส่ฉายา และปุ่มไว้ภายหลัง
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        side: BorderSide(color: colors.woodDark, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        onDismiss();
                      },
                      child: Text(
                        'ไว้ภายหลัง',
                        style: GoogleFonts.prompt(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: colors.woodDark,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: colors.woodDark, width: 1.5),
                        ),
                      ),
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        onEquipTitle();
                      },
                      child: Text(
                        'ใช้ฉายานี้เลย',
                        style: GoogleFonts.prompt(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
