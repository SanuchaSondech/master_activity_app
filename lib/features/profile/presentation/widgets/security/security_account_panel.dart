import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import 'package:master_activity_app/core/utils/app_assets.dart';
import 'package:master_activity_app/features/auth/presentation/providers/auth_state_provider.dart';

/// 🛡️ แผงความปลอดภัยและบัญชีผู้ใช้ (Security & Account Panel)
/// รวมการรีเซ็ตรหัสผ่าน, ปุ่มออกจากระบบ (Danger State) และลิงก์นโยบายความเป็นส่วนตัว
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
            'ไม่พบอีเมลของผู้ใช้ ไม่สามารถส่งลิงก์รีเซ็ตรหัสผ่านได้',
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
          side: BorderSide(color: context.colors.woodDark, width: 2),
        ),
        backgroundColor: context.colors.surface,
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
                  fontWeight: FontWeight.w800,
                  color: context.colors.woodDark,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'คุณต้องการออกจากบัญชี Master Activity ในเครื่องนี้ใช่หรือไม่?',
          style: GoogleFonts.prompt(color: context.colors.woodDark),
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
              backgroundColor: const Color(0xFFC85A3F),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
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
      await ref.read(authRepositoryProvider).signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;

    return Column(
      children: [
        // 📦 กล่องรวมเครื่องมือ Utility Panel
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.woodDark, width: 2),
            boxShadow: [
              BoxShadow(
                color: colors.woodDark.withValues(alpha: 0.15),
                offset: const Offset(0, 3),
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
                    const BorderRadius.vertical(top: Radius.circular(18)),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        IconAssets.keyConst,
                        width: 22,
                        height: 22,
                        colorFilter: ColorFilter.mode(
                          colors.woodDark,
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'รีเซ็ตรหัสผ่าน',
                              style: GoogleFonts.prompt(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: colors.woodDark,
                              ),
                            ),
                            Text(
                              'ส่งลิงก์เปลี่ยนรหัสไปยังอีเมลของคุณ',
                              style: GoogleFonts.prompt(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: colors.woodDark.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SvgPicture.asset(
                        IconAssets.arrowRightConst,
                        width: 14,
                        height: 14,
                        colorFilter: ColorFilter.mode(
                          colors.woodDark.withValues(alpha: 0.5),
                          BlendMode.srcIn,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Divider(
                height: 1,
                thickness: 1,
                color: colors.border,
              ),

              // แถวที่ 2: ออกจากระบบ (Danger State)
              InkWell(
                onTap: () => _handleSignOut(context, ref),
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(18)),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        IconAssets.logoutConst,
                        width: 22,
                        height: 22,
                        colorFilter: const ColorFilter.mode(
                          Color(0xFFC85A3F),
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ออกจากระบบ',
                              style: GoogleFonts.prompt(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFFC85A3F),
                              ),
                            ),
                            Text(
                              'ออกจากบัญชี Master Activity ในเครื่องนี้',
                              style: GoogleFonts.prompt(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: colors.woodDark.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SvgPicture.asset(
                        IconAssets.arrowRightConst,
                        width: 14,
                        height: 14,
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

        // 📜 ส่วนท้าย (Footer)
        Center(
          child: Column(
            children: [
              Text(
                'นโยบายความเป็นส่วนตัว • เงื่อนไขการให้บริการ',
                style: GoogleFonts.prompt(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: colors.woodDark.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Master Activity • v1.0.0',
                style: GoogleFonts.prompt(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: colors.woodDark.withValues(alpha: 0.45),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
