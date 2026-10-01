import 'package:flutter/material.dart';
import '../../models/calendar_event_model.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../../utils/calendar_matrix_helper.dart';
import '../motion/motion.dart';

/// 👁️ โหมดแสดงรายละเอียดกิจกรรม (Viewing Mode Component)
/// สกัดออกมาจาก EventDetailCardContent ตาม Phase 2 Task 2.1.1
class EventDetailDisplay extends StatelessWidget {
  final CalendarEvent event;
  final VoidCallback onEditPressed;
  final VoidCallback onToggleComplete;
  final VoidCallback onClose;

  const EventDetailDisplay({
    super.key,
    required this.event,
    required this.onEditPressed,
    required this.onToggleComplete,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final String dateStr = CalendarMatrixHelper.formatThaiShortDate(event.date);
    final isCompleted = event.isCompleted;
    final selectedColor = event.color;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        // 🏷️ 1. หัวข้อกิจกรรม + ปุ่มปิด [X]
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: selectedColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: (event.icon != null &&
                        event.icon!.isNotEmpty &&
                        event.icon != '🗓️' &&
                        event.icon != '📅')
                    ? Text(event.icon!, style: const TextStyle(fontSize: 15))
                    : Icon(Icons.event_note_rounded, size: 16, color: selectedColor),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                event.title,
                style: TextStyle(
                  fontFamily: 'Prompt',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isCompleted ? colors.textSecondary : colors.textPrimary,
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              onPressed: onClose,
              icon: Icon(Icons.close_rounded, size: 20, color: colors.textSecondary),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // 🏷️ 2. หมวดหมู่ & แท็ก
        Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: selectedColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: selectedColor.withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(color: selectedColor, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    event.calendarName
                        .replaceAll('🗓️', '')
                        .replaceAll('📅', '')
                        .replaceAll('📖', '')
                        .trim(),
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: selectedColor,
                    ),
                  ),
                ],
              ),
            ),
            if (event.category != null && event.category!.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: colors.border),
                ),
                child: Text(
                  '#${event.category}',
                  style: TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: 10),

        // 📅 3. แผงวันที่ & เวลา
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 14, color: selectedColor),
              const SizedBox(width: 6),
              Text(
                dateStr,
                style: TextStyle(
                  fontFamily: 'Prompt',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
              const Spacer(),
              Icon(Icons.access_time_rounded, size: 14, color: selectedColor),
              const SizedBox(width: 4),
              Text(
                event.isAllDay
                    ? 'ตลอดวัน'
                    : '${event.startTime ?? '09:00'} - ${event.endTime ?? '10:00'}',
                style: TextStyle(
                  fontFamily: 'Prompt',
                  fontSize: 11.5,
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        // 🔁 แถบแสดงการทำซ้ำ (Recurrence Summary Badge)
        if (event.isRecurring) ...[
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: selectedColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: selectedColor.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.repeat_rounded, size: 14, color: selectedColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    event.recurrenceRule!.getCollapsedSummary(event.date),
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: selectedColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],


        if (event.description != null && event.description!.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.notes_rounded, size: 14, color: colors.textSecondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    event.description!,
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 11.5,
                      color: colors.textPrimary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 12),

        // 🔘 4. ปุ่มแก้ไข และ Done/Undo
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 38,
                child: OutlinedButton.icon(
                  onPressed: onEditPressed,
                  icon: Icon(Icons.edit_outlined, size: 15, color: colors.textPrimary),
                  label: Text(
                    'แก้ไข',
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 0),
                    backgroundColor: colors.surface,
                    side: BorderSide(color: colors.border),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (isCompleted)
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: ElevatedButton.icon(
                    onPressed: onToggleComplete,
                    icon: const Icon(
                      Icons.undo_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Undo',
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.textSecondary,
                      padding: const EdgeInsets.symmetric(vertical: 0),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: CozyDelightButton(
                    label: 'Done',
                    icon: Icons.check_circle_outline_rounded,
                    backgroundColor: colors.success,
                    onAction: () async {
                      onToggleComplete();
                    },
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}
}