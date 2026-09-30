import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/base/app_theme_colors_extension.dart';
import '../../../../core/theme/widgets/theme_palette_selector.dart';
import '../widgets/calendar_workspace_viewport.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../widgets/rustic_log_appbar.dart';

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
    final colors = context.colors;
    final user = ref.read(currentUserProvider);
    final email = user?.email ?? 'ผู้ใช้งานทั่วไป';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          margin: const EdgeInsets.all(16),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          decoration: BoxDecoration(
            color: colors.butterToast,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.woodDark, width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x333D271D),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
              // Avatar
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: colors.brassGold,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.woodDark, width: 2),
                ),
                child: Icon(
                  Icons.person_rounded,
                  size: 36,
                  color: colors.woodDark,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'ชาวเมืองปราสาทแมว 🏰',
                style: GoogleFonts.itim(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colors.woodDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                email,
                style: GoogleFonts.prompt(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colors.woodDark.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: 16),
              const ThemePaletteSelector(showHeader: true),
              const SizedBox(height: 16),
              Divider(color: colors.border, thickness: 1.5),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.buttonPrimaryText,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: colors.woodDark, width: 1.5),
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
        ),
      );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.background, // สีพื้นหลังโทนครีมอบอุ่น (#FFFDF7)
      appBar: RusticLogAppBar(
        onProfileTap: () => _showProfileModal(context, ref),
      ),
      // 📱 Single-Screen Viewport ไร้ Scrollbar หน้าจอหลัก
      body: SafeArea(
        top: false,
        child: CalendarWorkspaceViewport(
          initialDate: initialDate,
          onDateSelected: onDateSelected,
          onAddEvent: onAddEvent,
        ),
      ),
    );
  }
}
