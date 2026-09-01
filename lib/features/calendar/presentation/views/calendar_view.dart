import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/master_calendar/calendar_workspace_viewport.dart';

/// 📱 หน้าจอหลักของปฏิทิน (Calendar View Screen)
/// หน้าจอระดับ Presentation ที่เรียบง่าย คลีน และเรียกใช้ง่าย
/// โดยส่งต่อการจัดการ Layout, Animations, Focus Coordination, และ States ทั้งหมดให้ Core Widgets ดูแลเบื้องหลัง
class CalendarScreen extends StatelessWidget {
  final DateTime? initialDate;
  final ValueChanged<DateTime>? onDateSelected;
  final VoidCallback? onAddEvent;

  const CalendarScreen({
    super.key,
    this.initialDate,
    this.onDateSelected,
    this.onAddEvent,
  });

  @override
  Widget build(BuildContext context) {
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
