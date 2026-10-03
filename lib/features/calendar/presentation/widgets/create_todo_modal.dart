import 'package:flutter/material.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/widgets/event_modal/event_modal.dart';
import '../../../../core/models/calendar_shelf_item_model.dart';
import '../../../../core/widgets/motion/motion.dart';

/// Modal สร้าง Todo / กิจกรรมใหม่ (Feature Launcher)
/// ทำหน้าที่เป็น Simple Launcher สำหรับเปิด `CreateTodoForm` จาก `core/widgets/event_modal/`
class CreateTodoModal extends StatelessWidget {
  final DateTime initialDate;
  final ValueChanged<CalendarEvent> onCreated;
  final List<CalendarShelfItem>? availableCalendars;
  final String? initialCalendarTitle;

  const CreateTodoModal({
    super.key,
    required this.initialDate,
    required this.onCreated,
    this.availableCalendars,
    this.initialCalendarTitle,
  });

  /// ฟังก์ชันเปิด Modal จากจุดกดจริง (Origin-Aware Morphing)
  static Future<void> show(
    BuildContext context, {
    required DateTime initialDate,
    required ValueChanged<CalendarEvent> onCreated,
    List<CalendarShelfItem>? availableCalendars,
    String? initialCalendarTitle,
    Rect? sourceRect,
  }) {
    final screenSize = MediaQuery.of(context).size;
    final fallbackRect = Rect.fromCenter(
      center: Offset(screenSize.width - 60, screenSize.height - 120),
      width: 60,
      height: 36,
    );
    final originRect = sourceRect ?? fallbackRect;

    return Navigator.of(context).push(
      CozyMorphModalRoute<void>(
        sourceRect: originRect,
        targetHeight: 445.0,
        builder: (ctx) => CreateTodoModal(
          initialDate: initialDate,
          onCreated: onCreated,
          availableCalendars: availableCalendars,
          initialCalendarTitle: initialCalendarTitle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CreateTodoForm(
      initialDate: initialDate,
      onCreated: onCreated,
      availableCalendars: availableCalendars,
      initialCalendarTitle: initialCalendarTitle,
    );
  }
}
