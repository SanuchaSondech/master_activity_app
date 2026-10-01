import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/utils/app_assets.dart';
import '../../domain/entities/user_profile.dart';
import '../providers/user_profile_provider.dart';
import 'avatar_selection_sheet.dart';
import 'birthday_wheel_dialog.dart';
import 'shared/name_edit_dialog.dart';

/// 🐱 ส่วนแสดงหัวเรื่องโปรไฟล์ (Profile Hero Header) สไตล์ Open Horizontal Layout
/// ถอดรหัสเป๊ะ 1:1 จาก Prototype (.profile-hero-open):
/// - ไม่มีกล่องสี่เหลี่ยมคลุมด้านนอก (Open Breathing Canvas)
/// - ซ้าย: รูปอวตารมนเหลี่ยม 82x82 (Radius 24px) พร้อมป้ายดินสอแก้ไขสี Terracotta
/// - ขวา: คอลัมน์ข้อมูล (ชื่อ + ดินสอ, ฉายาตัวหนังสือสี Terracotta ไม่มีกรอบ, วันเกิดพร้อมไอคอนเค้ก)
/// - เส้นขอบคั่นด้านล่างบาง 1.5px สี #E5DDD0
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

  void _openNameEditor(BuildContext context) {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (ctx) => NameEditDialog(
        currentName: widget.profile.displayName,
        onSave: (newName) {
          ref.read(userProfileProvider.notifier).updateProfile(displayName: newName);
        },
      ),
    );
  }

  void _openBirthdayPicker(BuildContext context) async {
    HapticFeedback.lightImpact();
    final selectedDate = await BirthdayWheelDialog.show(
      context,
      initialDate: widget.profile.birthday,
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
      'มกราคม',
      'กุมภาพันธ์',
      'มีนาคม',
      'เมษายน',
      'พฤษภาคม',
      'มิถุนายน',
      'กรกฎาคม',
      'สิงหาคม',
      'กันยายน',
      'ตุลาคม',
      'พฤศจิกายน',
      'ธันวาคม'
    ];
    return '${bday.day} ${months[bday.month - 1]} ${bday.year + 543}';
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 4, right: 4, bottom: 18),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE5DDD0), width: 1.5),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 🐱 รูปภาพอวตารทรงมนเหลี่ยม (82x82, Radius 24px)
          GestureDetector(
            onTapDown: (_) => setState(() => _isAvatarPressed = true),
            onTapUp: (_) => setState(() => _isAvatarPressed = false),
            onTapCancel: () => setState(() => _isAvatarPressed = false),
            onTap: () {
              HapticFeedback.selectionClick();
              AvatarSelectionSheet.show(context);
            },
            child: AnimatedScale(
              scale: _isAvatarPressed ? 0.94 : 1.0,
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeOutBack,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFDF9),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFF2B1D16),
                        width: 3.5,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33452E1E),
                          offset: Offset(0, 4),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: _buildAvatarImage(profile.avatarUrl),
                    ),
                  ),

                  // ✏️ แท็กดินสอแก้ไขมุมขวาล่าง
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE07A5F),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF2B1D16),
                          width: 2.0,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0xFF2B1D16),
                            offset: Offset(0, 1.5),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.edit_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 16),

          // 🏷️ คอลัมน์ข้อมูลด้านขวา (ชื่อผู้ใช้, ฉายา, วันเกิด)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. แถวชื่อผู้ใช้ + ไอคอนดินสอแก้ไข
                GestureDetector(
                  onTap: () => _openNameEditor(context),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          profile.displayName,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.prompt(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF2B1D16),
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.edit_rounded,
                        size: 15,
                        color: Color(0xFFE07A5F),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 3),

                // 2. ป้ายฉายาแบบโปร่งสะอาดตา (Clean Text Title, No Card Box)
                Text(
                  'ฉายา: ${profile.equippedTitle}',
                  style: GoogleFonts.prompt(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFE07A5F),
                  ),
                ),

                const SizedBox(height: 5),

                // 3. วันเกิด พร้อมไอคอนเค้กวันเกิด
                GestureDetector(
                  onTap: () => _openBirthdayPicker(context),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        ProfileAssets.cakeConst,
                        width: 14,
                        height: 14,
                        colorFilter: const ColorFilter.mode(
                          Color(0xFF7C6E65),
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          _formatBirthday(profile.birthday),
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.prompt(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF7C6E65),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarImage(String? avatarUrl) {
    if (avatarUrl == null || avatarUrl.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(4.0),
        child: SvgPicture.asset(
          ProfileAssets.avatarCatConst,
          fit: BoxFit.contain,
        ),
      );
    }

    if (avatarUrl.startsWith('assets/')) {
      return Padding(
        padding: const EdgeInsets.all(4.0),
        child: SvgPicture.asset(
          avatarUrl,
          fit: BoxFit.contain,
        ),
      );
    }

    if (avatarUrl.startsWith('http://') || avatarUrl.startsWith('https://')) {
      return Image.network(
        avatarUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Padding(
          padding: const EdgeInsets.all(4.0),
          child: SvgPicture.asset(
            ProfileAssets.avatarCatConst,
            fit: BoxFit.contain,
          ),
        ),
      );
    }

    try {
      final file = File(avatarUrl);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Padding(
            padding: const EdgeInsets.all(4.0),
            child: SvgPicture.asset(
              ProfileAssets.avatarCatConst,
              fit: BoxFit.contain,
            ),
          ),
        );
      }
    } catch (_) {}

    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: SvgPicture.asset(
        ProfileAssets.avatarCatConst,
        fit: BoxFit.contain,
      ),
    );
  }
}
