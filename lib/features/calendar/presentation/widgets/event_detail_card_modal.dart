import 'package:flutter/material.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/widgets/event_modal/event_modal.dart';
import '../../../../core/models/calendar_shelf_item_model.dart';
import '../../../../core/widgets/motion/motion.dart';

/// Modal แสดงการ์ดรายละเอียดกิจกรรม (Feature Launcher)
/// ทำหน้าที่เป็น Simple Launcher สำหรับเปิด `EventDetailCardContent` จาก `core/widgets/event_modal/`
class EventDetailCardModal extends StatelessWidget {
  final CalendarEvent event;
  final ValueChanged<CalendarEvent> onToggleComplete;
  final ValueChanged<CalendarEvent>? onUpdateEvent;
  final ValueChanged<CalendarEvent>? onDeleteEvent;
  final List<CalendarShelfItem>? availableCalendars;
  final bool initialIsEditing;
  final Rect? sourceRect;

  const EventDetailCardModal({
    super.key,
    required this.event,
    required this.onToggleComplete,
    this.onUpdateEvent,
    this.onDeleteEvent,
    this.availableCalendars,
    this.initialIsEditing = false,
    this.sourceRect,
  });

  /// ฟังก์ชันเปิด Modal จากพิกัดการ์ดต้นทาง (Origin-Aware Morphing)
  static Future<void> show(
    BuildContext context, {
    required CalendarEvent event,
    required ValueChanged<CalendarEvent> onToggleComplete,
    ValueChanged<CalendarEvent>? onUpdateEvent,
    ValueChanged<CalendarEvent>? onDeleteEvent,
    List<CalendarShelfItem>? availableCalendars,
    bool initialIsEditing = false,
    Rect? sourceRect,
  }) {
    final screenSize = MediaQuery.of(context).size;
    final fallbackRect = Rect.fromCenter(
      center: Offset(screenSize.width / 2, screenSize.height / 2),
      width: 100,
      height: 50,
    );
    final originRect = sourceRect ?? fallbackRect;
    final hasDesc = event.description != null && event.description!.trim().isNotEmpty;
    final targetHeight = initialIsEditing ? 445.0 : (hasDesc ? 230.0 : 185.0);

    return Navigator.of(context).push(
      CozyMorphModalRoute<void>(
        sourceRect: originRect,
        targetHeight: targetHeight,
        builder: (ctx) => EventDetailCardModal(
          event: event,
          onToggleComplete: onToggleComplete,
          onUpdateEvent: onUpdateEvent,
          onDeleteEvent: onDeleteEvent,
          availableCalendars: availableCalendars,
          initialIsEditing: initialIsEditing,
          sourceRect: originRect,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return EventDetailCardContent(
      event: event,
      onToggleComplete: onToggleComplete,
      onUpdateEvent: onUpdateEvent,
      onDeleteEvent: onDeleteEvent,
      availableCalendars: availableCalendars,
      initialIsEditing: initialIsEditing,
      onSwitchToEdit: () {
        Navigator.of(context).pop();
        EventDetailCardModal.show(
          context,
          event: event,
          onToggleComplete: onToggleComplete,
          onUpdateEvent: onUpdateEvent,
          onDeleteEvent: onDeleteEvent,
          availableCalendars: availableCalendars,
          initialIsEditing: true,
          sourceRect: sourceRect,
        );
      },
    );
  }
}
