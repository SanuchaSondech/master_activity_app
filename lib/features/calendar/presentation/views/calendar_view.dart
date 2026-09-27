import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/master_calendar/calendar_workspace_viewport.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';

/// 📱 หน้าจอหลักของปฏิทิน (Calendar View Screen)
/// หน้าจอระดับ Presentation ที่เรียบง่าย คลีน และเรียกใช้ง่าย
/// โดยส่งต่อการจัดการ Layout, Animations, Focus Coordination, และ States ทั้งหมดให้ Core Widgets ดูแลเบื้องหลัง
class CalendarScreen extends ConsumerWidget {
  final DateTime? initialDate;
  final ValueChanged<DateTime>? onDateSelected;
  final VoidCallback? onAddEvent;

  const CalendarScreen({
    super.key,
    this.initialDate,
    this.onDateSelected,
    this.onAddEvent,
  });

  void _showProfileModal(BuildContext context, WidgetRef ref) {
    HapticFeedback.lightImpact();
    final user = ref.read(currentUserProvider);
    final email = user?.email ?? 'ผู้ใช้งานทั่วไป';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          decoration: BoxDecoration(
            color: AppColors.butterToast,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.woodDark, width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x333D271D),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Avatar
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.brassGold,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.woodDark, width: 2),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 36,
                  color: AppColors.woodDark,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'ชาวเมืองปราสาทแมว 🏰',
                style: GoogleFonts.itim(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.woodDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                email,
                style: GoogleFonts.prompt(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.woodDark.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: 20),
              const Divider(color: AppColors.border, thickness: 1.5),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.terracotta,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: AppColors.woodDark, width: 1.5),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.logout_rounded, color: Colors.white, size: 20),
                  label: Text(
                    'ออกจากระบบ',
                    style: GoogleFonts.prompt(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  onPressed: () async {
                    HapticFeedback.mediumImpact();
                    Navigator.of(ctx).pop();
                    await ref.read(authRepositoryProvider).signOut();
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.bgLight, // สีพื้นหลังโทนครีมอบอุ่น (#FFFDF7)
      appBar: AppBar(
        title: const Text(
          'Master Activity',
          style: TextStyle(
            fontFamily: 'Prompt',
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.bgLight,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.butterToast,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.woodDark, width: 1.5),
              ),
              child: const Icon(
                Icons.person_rounded,
                color: AppColors.woodDark,
                size: 20,
              ),
            ),
            tooltip: 'ข้อมูลผู้ใช้งาน',
            onPressed: () => _showProfileModal(context, ref),
          ),
          const SizedBox(width: 8),
        ],
      ),
      // 📱 Single-Screen Viewport ไร้ Scrollbar หน้าจอหลัก
      body: SafeArea(
        child: CalendarWorkspaceViewport(
          initialDate: initialDate,
          onDateSelected: onDateSelected,
          onAddEvent: onAddEvent,
        ),
      ),
    );
  }
}
