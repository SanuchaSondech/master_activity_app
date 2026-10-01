import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import 'package:master_activity_app/core/utils/app_assets.dart';
import 'package:master_activity_app/features/auth/presentation/providers/auth_notifier_provider.dart';
import 'package:master_activity_app/features/auth/presentation/providers/auth_state_provider.dart';
import 'package:master_activity_app/core/errors/errors.dart';

/// 🛡️ แผงความปลอดภัยและบัญชีผู้ใช้ (Security & Account Panel)
/// ถอดรหัสเป๊ะ 1:1 จาก Prototype (.utility-panel-box):
/// - Section Headline ด้านนอก: ไอคอนโล่ห์ (20px) + "ความปลอดภัยและบัญชี"
/// - กล่องขอบ 2px #452E1E รัศมี 14px พื้น #FFFDF9
/// - แถวรีเซ็ตรหัสผ่าน + แถวออกจากระบบ (Danger)
/// - Footer: ลิงก์นโยบายความเป็นส่วนตัว + เวอร์ชั่น
class SecurityAccountPanel extends ConsumerWidget {
  const SecurityAccountPanel({super.key});

  void _handleResetPassword(BuildContext context, WidgetRef ref) async {
    HapticFeedback.lightImpact();
    final user = ref.read(currentUserProvider);
    final email = user?.email;

    if (email == null || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppErrorHandler.msgUserEmailNotFound,
            style: GoogleFonts.prompt(),
          ),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: context.colors.woodDark, width: 2),
        ),
        backgroundColor: context.colors.surface,
        title: Text(
          'รีเซ็ตรหัสผ่าน',
          style: GoogleFonts.prompt(
            fontWeight: FontWeight.w800,
            color: context.colors.woodDark,
          ),
        ),
        content: Text(
          'ระบบจะส่งลิงก์สำหรับตั้งรหัสผ่านใหม่ไปยังอีเมล:\n$email\nคุณต้องการดำเนินการต่อหรือไม่?',
          style: GoogleFonts.prompt(
            color: context.colors.woodDark,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'ยกเลิก',
              style: GoogleFonts.prompt(color: context.colors.woodDark),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: context.colors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'ส่งอีเมล',
              style: GoogleFonts.prompt(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final error =
          await ref.read(authRepositoryProvider).resetPassword(email);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error ?? 'ส่งลิงก์ตั้งรหัสผ่านใหม่ไปยังอีเมล $email เรียบร้อยแล้ว',
              style: GoogleFonts.prompt(),
            ),
            backgroundColor: error == null ? Colors.green[800] : Colors.red[800],
          ),
        );
      }
    }
  }

  void _handleSignOut(BuildContext context, WidgetRef ref) async {
    HapticFeedback.mediumImpact();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF452E1E), width: 2.5),
        ),
        backgroundColor: const Color(0xFFFFFDF9),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: Color(0xFFC85A3F), size: 24),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'ยืนยันออกจากระบบ',
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.prompt(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF3E2919),
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'คุณต้องการออกจากบัญชี Master Activity ในเครื่องนี้ใช่หรือไม่?',
          style: GoogleFonts.prompt(
            color: const Color(0xFF3E2919),
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'ยกเลิก',
              style: GoogleFonts.prompt(
                color: const Color(0xFF7A5B45),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC85A3F),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(color: Color(0xFF452E1E), width: 1.5),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'ออกจากระบบ',
              style: GoogleFonts.prompt(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (context.mounted) {
        // นำทางออกจากหน้า Profile กลับไปที่หน้า Login ทันที
        context.go('/login');
      }
      await ref.read(authNotifierProvider.notifier).signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. หัวเรื่องภายนอก Section Headline
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              SvgPicture.asset(
                IconAssets.shieldConst,
                width: 20,
                height: 20,
                colorFilter: const ColorFilter.mode(
                  Color(0xFF2B1D16),
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'ความปลอดภัยและบัญชี',
                style: GoogleFonts.prompt(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF2B1D16),
                ),
              ),
            ],
          ),
        ),

        // 2. กล่องรวมเครื่องมือ Utility Panel
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDF9),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF452E1E), width: 2.0),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFF452E1E),
                offset: Offset(0, 2.5),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            children: [
              // แถวที่ 1: รีเซ็ตรหัสผ่าน
              InkWell(
                onTap: () => _handleResetPassword(context, ref),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        IconAssets.keyConst,
                        width: 20,
                        height: 20,
                        colorFilter: const ColorFilter.mode(
                          Color(0xFFD96B43),
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'รีเซ็ตรหัสผ่าน',
                              style: GoogleFonts.prompt(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF3E2919),
                              ),
                            ),
                            Text(
                              'ส่งลิงก์เปลี่ยนรหัสไปยังอีเมลของคุณ',
                              style: GoogleFonts.prompt(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF8C7662),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SvgPicture.asset(
                        IconAssets.arrowRightConst,
                        width: 16,
                        height: 16,
                        colorFilter: const ColorFilter.mode(
                          Color(0xFFA96E3A),
                          BlendMode.srcIn,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFE8D9C5),
                indent: 14,
                endIndent: 14,
              ),

              // แถวที่ 2: ออกจากระบบ (Danger State)
              InkWell(
                onTap: () => _handleSignOut(context, ref),
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(12)),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        IconAssets.logoutConst,
                        width: 20,
                        height: 20,
                        colorFilter: const ColorFilter.mode(
                          Color(0xFFC85A3F),
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ออกจากระบบ',
                              style: GoogleFonts.prompt(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFFC85A3F),
                              ),
                            ),
                            Text(
                              'ออกจากบัญชี Master Activity ในเครื่องนี้',
                              style: GoogleFonts.prompt(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFB86B56),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SvgPicture.asset(
                        IconAssets.arrowRightConst,
                        width: 16,
                        height: 16,
                        colorFilter: const ColorFilter.mode(
                          Color(0xFFC85A3F),
                          BlendMode.srcIn,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // 📜 ส่วนท้าย (Footer & Privacy Policy Link)
        Center(
          child: Column(
            children: [
              Text(
                'นโยบายความเป็นส่วนตัว',
                style: GoogleFonts.prompt(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF8C7662),
                  decoration: TextDecoration.underline,
                  decorationColor: const Color(0xFF8C7662),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Master Activity • v1.0.0',
                style: GoogleFonts.prompt(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFA3846D),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
