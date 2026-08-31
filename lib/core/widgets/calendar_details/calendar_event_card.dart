import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/calendar_event_model.dart';
import '../../../features/calendar/presentation/widgets/event_detail_card_modal.dart';

/// 🗂️ การ์ดแสดงกิจกรรมแต่ละรายการ (Event Card Item)
class CalendarEventCard extends StatelessWidget {
  final CalendarEvent event;
  final int index;
  final VoidCallback onToggleCompletion;
  final ValueChanged<CalendarEvent> onUpdateEvent;

  const CalendarEventCard({
    super.key,
    required this.event,
    required this.index,
    required this.onToggleCompletion,
    required this.onUpdateEvent,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        EventDetailCardModal.show(
          context,
          event: event,
          onSave: onUpdateEvent,
        );
      },
      onLongPress: () {
        HapticFeedback.mediumImpact();
        EventDetailCardModal.show(
          context,
          event: event,
          onSave: onUpdateEvent,
        );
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
              onTap: onToggleCompletion,
              child: Container(
                width: 20,
                height: 20,
                margin: const EdgeInsets.only(top: 2, right: 8),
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

            // 📝 รายละเอียดกิจกรรม
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // 🏷️ ป้ายหมวดหมู่ปฏิทิน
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
                      const SizedBox(width: 6),

                      // ⏰ เวลา
                      Text(
                        event.isAllDay
                            ? 'ตลอดวัน'
                            : '${event.startTime ?? ''} - ${event.endTime ?? ''}',
                        style: TextStyle(
                          fontFamily: 'Prompt',
                          fontSize: 10.5,
                          color: const Color(0xFF8D99AE),
                          decoration: event.isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),

                  // 📌 หัวข้อกิจกรรม
                  Text(
                    event.title,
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
  }
}
