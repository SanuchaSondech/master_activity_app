import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../../models/calendar_event_model.dart';
import '../../models/calendar_shelf_item_model.dart';

/// 🗂️ การ์ดแสดงกิจกรรมแต่ละรายการ (Event Card Item)
class CalendarEventCard extends StatelessWidget {
  final CalendarEvent event;
  final int index;
  final VoidCallback onToggleCompletion;
  final ValueChanged<CalendarEvent> onUpdateEvent;
  final VoidCallback? onDeleteEvent;
  final List<CalendarShelfItem>? availableCalendars;
  final void Function(BuildContext context, CalendarEvent event, [Rect? sourceRect])? onTapCard;

  const CalendarEventCard({
    super.key,
    required this.event,
    required this.index,
    required this.onToggleCompletion,
    required this.onUpdateEvent,
    this.onDeleteEvent,
    this.availableCalendars,
    this.onTapCard,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        final renderBox = context.findRenderObject() as RenderBox?;
        final rect = renderBox != null
            ? (renderBox.localToGlobal(Offset.zero) & renderBox.size)
            : null;
        onTapCard?.call(context, event, rect);
      },
      onLongPress: () {
        HapticFeedback.mediumImpact();
        final renderBox = context.findRenderObject() as RenderBox?;
        final rect = renderBox != null
            ? (renderBox.localToGlobal(Offset.zero) & renderBox.size)
            : null;
        onTapCard?.call(context, event, rect);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: event.isCompleted ? colors.surface.withValues(alpha: 0.6) : colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: event.isCompleted ? colors.border.withValues(alpha: 0.7) : colors.border,
            width: 1.2,
          ),
          boxShadow: event.isCompleted
              ? null
              : [
                  BoxShadow(
                    color: colors.woodDark.withValues(alpha: 0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔘 Interactive Checkbox
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggleCompletion,
              child: Padding(
                padding: const EdgeInsets.only(top: 2, right: 10, bottom: 6, left: 2),
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: event.isCompleted ? event.color : Colors.transparent,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: event.isCompleted ? event.color : colors.textSecondary.withValues(alpha: 0.5),
                      width: 1.5,
                    ),
                  ),
                  child: event.isCompleted
                      ? Icon(Icons.check_rounded, size: 14, color: colors.surface)
                      : null,
                ),
              ),
            ),

            // 📝 รายละเอียดกิจกรรม
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 5,
                    runSpacing: 2,
                    children: [
                      // 📖 ป้ายเล่มปฏิทิน (หน่วยใหญ่บนหิ้ง)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: event.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          event.calendarName,
                          style: TextStyle(
                            fontFamily: 'Prompt',
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: event.color,
                          ),
                        ),
                      ),

                      // 📁 ป้ายหมวดหมู่ย่อย (Sub-Category Tag)
                      if (event.category != null && event.category!.isNotEmpty && event.category != 'ทั่วไป')
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: colors.border, width: 0.8),
                          ),
                          child: Text(
                            '#${event.category}',
                            style: TextStyle(
                              fontFamily: 'Prompt',
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),

                      // ⏰ เวลา
                      Text(
                        event.isAllDay
                            ? 'ตลอดวัน'
                            : '${event.startTime ?? ''} - ${event.endTime ?? ''}',
                        style: TextStyle(
                          fontFamily: 'Prompt',
                          fontSize: 10,
                          color: colors.textSecondary,
                          decoration: event.isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),

                  // 📌 หัวข้อกิจกรรม
                  Text(
                    '${event.icon != null && event.icon!.isNotEmpty ? '${event.icon} ' : ''}${event.title}',
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: event.isCompleted ? colors.textSecondary : colors.textPrimary,
                      decoration: event.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),

                  // 📝 รายละเอียดบันทึก (ถ้ามี)
                  if (event.description != null && event.description!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      event.description!,
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 10,
                        color: colors.textSecondary.withValues(alpha: 0.7),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
