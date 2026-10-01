import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../../../../core/utils/app_assets.dart';
import '../../domain/entities/user_profile.dart';
import '../providers/user_profile_provider.dart';
import 'birthday_wheel_dialog.dart';

/// 🐱 ส่วนแสดงหัวเรื่องโปรไฟล์ (Profile Hero Header)
/// ประกอบด้วย Avatar โค้งมน, ปุ่มแก้ไขวันเกิด, ป้ายฉายา และแถบเลเวล EXP
class ProfileHeroHeader extends ConsumerStatefulWidget {
  final UserProfile profile;

  const ProfileHeroHeader({
    super.key,
    required this.profile,
  });

  @override
  ConsumerState<ProfileHeroHeader> createState() => _ProfileHeroHeaderState();
}

class _ProfileHeroHeaderState extends ConsumerState<ProfileHeroHeader> {
  bool _isAvatarPressed = false;

  void _openBirthdayPicker(BuildContext context) async {
    HapticFeedback.lightImpact();
    final selectedDate = await showDialog<DateTime>(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => BirthdayWheelDialog(
        initialDate: widget.profile.birthday,
      ),
    );

    if (selectedDate != null) {
      await ref
          .read(userProfileProvider.notifier)
          .updateProfile(birthday: selectedDate);
    }
  }

  String _formatBirthday(DateTime? bday) {
    if (bday == null) return 'ยังไม่ได้ระบุ';
    final months = [
      'ม.ค.',
      'ก.พ.',
      'มี.ค.',
      'เม.ย.',
      'พ.ค.',
      'มิ.ย.',
      'ก.ค.',
      'ส.ค.',
      'ก.ย.',
      'ต.ค.',
      'พ.ย.',
      'ธ.ค.'
    ];
    return '${bday.day} ${months[bday.month - 1]} ${bday.year + 543}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final profile = widget.profile;

    // คำนวณความคืบหน้า EXP ในเลเวลปัจจุบัน (100 EXP ต่อ 1 เลเวล)
    final expInCurrentLevel = profile.currentExp % 100;
    final progress = (expInCurrentLevel / 100.0).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.woodDark, width: 2),
        boxShadow: [
          BoxShadow(
            color: colors.woodDark.withValues(alpha: 0.2),
            offset: const Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 🐱 รูปภาพอวตารพร้อมเอฟเฟกต์เด้งดึ๋งเมื่อแตะ
          GestureDetector(
            onTapDown: (_) => setState(() => _isAvatarPressed = true),
            onTapUp: (_) => setState(() => _isAvatarPressed = false),
            onTapCancel: () => setState(() => _isAvatarPressed = false),
            onTap: () {
              HapticFeedback.selectionClick();
            },
            child: AnimatedScale(
              scale: _isAvatarPressed ? 0.92 : 1.0,
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeOutBack,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.wallPaper,
                      border: Border.all(color: colors.woodDark, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: colors.woodDark.withValues(alpha: 0.3),
                          offset: const Offset(0, 3),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: SvgPicture.asset(
                          profile.avatarUrl ?? ProfileAssets.avatarCatConst,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  // ป้ายเลเวลทรงกลมมุมขวาล่าง
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.accent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colors.woodDark, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: colors.woodDark.withValues(alpha: 0.4),
                            offset: const Offset(0, 2),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Text(
                        'Lv.${profile.currentLevel}',
                        style: GoogleFonts.prompt(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: colors.woodDark,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // 🏷️ ชื่อผู้ใช้และป้ายฉายา
          Text(
            profile.displayName,
            style: GoogleFonts.prompt(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: colors.woodDark,
            ),
          ),
          const SizedBox(height: 4),

          // ป้ายฉายา (Equipped Title Badge)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: colors.butterToast,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: colors.woodDark.withValues(alpha: 0.6),
                width: 1.2,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 13,
                  color: colors.woodDark,
                ),
                const SizedBox(width: 4),
                Text(
                  profile.equippedTitle,
                  style: GoogleFonts.prompt(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: colors.woodDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 🎂 วันเกิด และปุ่มเปิด Birthday Wheel Dialog
          InkWell(
            onTap: () => _openBirthdayPicker(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: colors.wallPaper,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.woodDark.withValues(alpha: 0.5),
                  width: 1.2,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    ProfileAssets.cakeConst,
                    width: 15,
                    height: 15,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'วันเกิด: ${_formatBirthday(profile.birthday)}',
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.prompt(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.woodDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.edit_calendar_rounded,
                    size: 14,
                    color: colors.woodDark.withValues(alpha: 0.7),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ⚡ แถบ EXP Progress Bar สไตล์ไม้พร้อมเงาลึก
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'EXP ความสำเร็จ',
                    style: GoogleFonts.prompt(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: colors.woodDark.withValues(alpha: 0.8),
                    ),
                  ),
                  Text(
                    '$expInCurrentLevel / 100 EXP',
                    style: GoogleFonts.prompt(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: colors.woodDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Container(
                height: 10,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colors.wallPaper,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: colors.woodDark, width: 1.5),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: progress,
                      child: Container(
                        decoration: BoxDecoration(
                          color: colors.secondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
