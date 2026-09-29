import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    return Builder(
      builder: (itemContext) {
        return GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            final renderBox = itemContext.findRenderObject() as RenderBox?;
            final rect = renderBox != null
                ? (renderBox.localToGlobal(Offset.zero) & renderBox.size)
                : null;
            onTapCard?.call(itemContext, event, rect);
          },
          onLongPress: () {
            HapticFeedback.mediumImpact();
            final renderBox = itemContext.findRenderObject() as RenderBox?;
            final rect = renderBox != null
                ? (renderBox.localToGlobal(Offset.zero) & renderBox.size)
                : null;
            onTapCard?.call(itemContext, event, rect);
          },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: event.isCompleted ? const Color(0xFFF9F7F4) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: event.isCompleted ? const Color(0xFFE5DDD3) : const Color(0xFFEDE8E1),
            width: 1.2,
          ),
          boxShadow: event.isCompleted
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x06000000),
                    blurRadius: 5,
                    offset: Offset(0, 2),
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
                      color: event.isCompleted ? event.color : const Color(0xFFB0A8A0),
                      width: 1.5,
                    ),
                  ),
                  child: event.isCompleted
                      ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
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
                            color: const Color(0xFFFAF6EE),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFFE5DDD3), width: 0.8),
                          ),
                          child: Text(
                            '#${event.category}',
                            style: const TextStyle(
                              fontFamily: 'Prompt',
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF8D99AE),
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
                          color: const Color(0xFF8D99AE),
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
                      color: event.isCompleted ? const Color(0xFFB0A8A0) : const Color(0xFF3D405B),
                      decoration: event.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),

                  // 📝 รายละเอียดบันทึก (ถ้ามี)
                  if (event.description != null && event.description!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      event.description!,
                      style: const TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 10,
                        color: Color(0xFFB0A8A0),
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
      },
    );
  }
}
