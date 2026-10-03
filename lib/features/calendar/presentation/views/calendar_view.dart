import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../widgets/calendar_workspace_viewport.dart';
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
    context.push('/profile');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    return Scaffold(
      resizeToAvoidBottomInset: false,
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