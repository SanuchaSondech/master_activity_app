import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../../../calendar/presentation/widgets/rustic_log_appbar.dart';
import '../../domain/entities/user_profile.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/cabinet/achievement_drawer_sheet.dart';
import '../widgets/cabinet/trophy_cabinet_showcase.dart';
import '../widgets/profile_hero_header.dart';

/// 🌲 หน้าจอโปรไฟล์ผู้ใช้ฉบับเต็ม (Profile Screen)
/// ออกแบบตาม Rustic Storybook Design System ผสานกลิ่นอายงานไม้และสัตว์เลี้ยง
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: RusticLogAppBar(
        title: 'โปรไฟล์ของฉัน',
        showBackButton: true,
        showProfileButton: false,
        onBackTap: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        },
      ),
      body: SafeArea(
        top: false,
        child: profileAsync.when(
          data: (profile) {
            final activeProfile = profile ??
                UserProfile.initial(
                  'guest_user',
                  displayName: 'นักผจญภัยมือใหม่',
                );

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. ส่วนหัวโปรไฟล์ Hero Header (Avatar + Title + Birthday + Level EXP)
                  ProfileHeroHeader(profile: activeProfile),

                  const SizedBox(height: 16),

                  // 2. ตู้กระจกแสดงเหรียญรางวัล (Trophy Cabinet Showcase)
                  TrophyCabinetShowcase(
                    onOpenDrawer: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.transparent,
                        isScrollControlled: true,
                        builder: (ctx) => const AchievementDrawerSheet(),
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // ส่วนแสดงพื้นที่ว่างสำหรับ Phase 4 (ธีมสัตว์เลี้ยง, สิทธิพิเศษพรีเมียม และความปลอดภัย)
                  Container(
                    padding: const EdgeInsets.all(16),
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
                        Icon(
                          Icons.palette_rounded,
                          size: 30,
                          color: colors.woodDark.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'พาเลทธีมสัตว์เลี้ยง & สิทธิ์สมาชิกพรีเมียม',
                          style: GoogleFonts.prompt(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: colors.woodDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'กำลังโหลดข้อมูลใน Phase 4...',
                          style: GoogleFonts.prompt(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: colors.woodDark.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
          loading: () => Center(
            child: CircularProgressIndicator(
              color: colors.primary,
            ),
          ),
          error: (err, stack) => Center(
            child: Text(
              'ไม่สามารถโหลดโปรไฟล์ได้: $err',
              style: GoogleFonts.prompt(
                color: colors.woodDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
