import 'package:flutter/material.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/widgets/event_modal/event_modal.dart';
import '../../../../core/widgets/mini_calendar_on_shelf/calendar_shelf.dart';

/// 📝 Modal สร้าง Todo / กิจกรรมใหม่ (Feature Launcher)
/// ทำหน้าที่เป็น Simple Launcher สำหรับเปิด `CreateTodoForm` จาก `core/widgets/event_modal/`
class CreateTodoModal extends StatelessWidget {
  final DateTime initialDate;
  final ValueChanged<CalendarEvent> onCreated;
  final List<CalendarShelfItem>? availableCalendars;

  const CreateTodoModal({
    super.key,
    required this.initialDate,
    required this.onCreated,
    this.availableCalendars,
  });

  /// 🚀 ฟังก์ชันเปิด Modal สำเร็จรูป เรียกใช้ได้ทันทีในบรรทัดเดียว
  static Future<void> show(
    BuildContext context, {
    required DateTime initialDate,
    required ValueChanged<CalendarEvent> onCreated,
    List<CalendarShelfItem>? availableCalendars,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, anim1, anim2) => CreateTodoModal(
        initialDate: initialDate,
        onCreated: onCreated,
        availableCalendars: availableCalendars,
      ),
      transitionBuilder: (context, anim1, anim2, child) {
        final curved = CurvedAnimation(parent: anim1, curve: Curves.easeOutBack);
        return ScaleTransition(
          scale: curved,
          child: FadeTransition(opacity: anim1, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return CreateTodoForm(
      initialDate: initialDate,
      onCreated: onCreated,
      availableCalendars: availableCalendars,
    );
  }
}
