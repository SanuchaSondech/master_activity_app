import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import 'package:master_activity_app/core/errors/errors.dart';
import '../../../calendar/presentation/widgets/rustic_log_appbar.dart';
import '../../domain/entities/user_profile.dart';
import '../providers/achievement_providers.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/cabinet/achievement_drawer_sheet.dart';
import '../widgets/cabinet/trophy_cabinet_showcase.dart';
import '../widgets/perks/barn_door_accordion.dart';
import '../widgets/profile_hero_header.dart';
import '../widgets/security/security_account_panel.dart';
import '../widgets/theme_matrix/theme_matrix_section.dart';

/// 🌲 หน้าจอโปรไฟล์ผู้ใช้ฉบับเต็ม (Profile Screen)
/// ออกแบบตาม Rustic Storybook Design System ผสานกลิ่นอายงานไม้และสัตว์เลี้ยง
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // สั่งให้ระบบตรวจวัดและปลดล็อกเควสต์ทุกหมวดหมู่เมื่อเปิดหน้า Profile
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(achievementTriggerServiceProvider).triggerAllEvaluation();
      ref.invalidate(achievementProgressMapProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: RusticLogAppBar(
        title: 'โปรไฟล์ของฉัน',
        showBackButton: true,
        showProfileButton: false,
        showIvyBranch: false,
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

                  // 3. ส่วนเลือกธีมและพาเลทสีประจำตัว (2-Axis Theme Matrix)
                  const ThemeMatrixSection(),

                  const SizedBox(height: 16),

                  // 4. สิทธิพิเศษพรีเมียมประตูโรงนา (Barn Door Accordion)
                  const BarnDoorAccordion(),

                  const SizedBox(height: 16),

                  // 5. แผงความปลอดภัยและบัญชีผู้ใช้ (Security & Account Panel)
                  const SecurityAccountPanel(),

                  const SizedBox(height: 18),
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
              AppErrorHandler.handle(err).message,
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
