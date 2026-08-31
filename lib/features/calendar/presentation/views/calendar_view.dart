import 'package:flutter/material.dart';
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
      backgroundColor: const Color(0xFFFAF6EE), // สีพื้นหลังโทนครีมอบอุ่น
      appBar: AppBar(
        title: const Text('Master Activity'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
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
