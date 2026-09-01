import 'package:flutter/material.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/widgets/event_modal/event_modal.dart';

/// 🗂️ Modal แสดงการ์ดรายละเอียดกิจกรรม (Feature Launcher)
/// ทำหน้าที่เป็น Simple Launcher สำหรับเปิด `EventDetailCardContent` จาก `core/widgets/event_modal/`
class EventDetailCardModal extends StatelessWidget {
  final CalendarEvent event;
  final ValueChanged<CalendarEvent> onToggleComplete;
  final ValueChanged<CalendarEvent>? onUpdateEvent;
  final ValueChanged<CalendarEvent>? onDeleteEvent;

  const EventDetailCardModal({
    super.key,
    required this.event,
    required this.onToggleComplete,
    this.onUpdateEvent,
    this.onDeleteEvent,
  });

  /// 🚀 ฟังก์ชันเปิด Modal จากกึ่งกลางหน้าจอ
  static Future<void> show(
    BuildContext context, {
    required CalendarEvent event,
    required ValueChanged<CalendarEvent> onToggleComplete,
    ValueChanged<CalendarEvent>? onUpdateEvent,
    ValueChanged<CalendarEvent>? onDeleteEvent,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, anim1, anim2) => EventDetailCardModal(
        event: event,
        onToggleComplete: onToggleComplete,
        onUpdateEvent: onUpdateEvent,
        onDeleteEvent: onDeleteEvent,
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
    return EventDetailCardContent(
      event: event,
      onToggleComplete: onToggleComplete,
      onUpdateEvent: onUpdateEvent,
      onDeleteEvent: onDeleteEvent,
    );
  }
}
