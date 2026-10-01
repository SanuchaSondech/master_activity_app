import 'package:flutter/material.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../../models/event_recurrence_rule.dart';
import '../../utils/app_date_time_picker.dart';
import '../../utils/calendar_matrix_helper.dart';
import 'smart_recurrence_selector.dart';

/// ⏰ แผงควบคุมวันที่และเวลา (พ.ศ. ภาษาไทย + ระบบเวลา 24 ชั่วโมง + การทำซ้ำอัจฉริยะ)
class CozyDateTimeBar extends StatelessWidget {
  final DateTime date;
  final ValueChanged<DateTime> onDateChanged;
  final bool isAllDay;
  final ValueChanged<bool> onAllDayChanged;
  final TimeOfDay startTime;
  final ValueChanged<TimeOfDay> onStartTimeChanged;
  final TimeOfDay endTime;
  final ValueChanged<TimeOfDay> onEndTimeChanged;
  final Color primaryColor;
  final EventRecurrenceRule? recurrenceRule;
  final ValueChanged<EventRecurrenceRule>? onRecurrenceRuleChanged;

  const CozyDateTimeBar({
    super.key,
    required this.date,
    required this.onDateChanged,
    required this.isAllDay,
    required this.onAllDayChanged,
    required this.startTime,
    required this.onStartTimeChanged,
    required this.endTime,
    required this.onEndTimeChanged,
    this.primaryColor = const Color(0xFFE07A5F),
    this.recurrenceRule,
    this.onRecurrenceRuleChanged,
  });


  String _formatTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _calculateDurationString(TimeOfDay start, TimeOfDay end) {
    int startMinutes = start.hour * 60 + start.minute;
    int endMinutes = end.hour * 60 + end.minute;

    if (endMinutes < startMinutes) {
      endMinutes += 24 * 60; // ข้ามวัน
    }

    final diffMinutes = endMinutes - startMinutes;
    if (diffMinutes == 0) {
      return '0 นาที';
    }

    final hours = diffMinutes ~/ 60;
    final minutes = diffMinutes % 60;

    if (hours > 0 && minutes > 0) {
      return '$hours ชม. $minutes นาที';
    } else if (hours > 0) {
      return '$hours ชม.';
    } else {
      return '$minutes นาที';
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await AppDateTimePickerHelper.pickThaiDate(
      context,
      initialDate: date,
      primaryColor: primaryColor,
    );
    if (picked != null) onDateChanged(picked);
  }

  Future<void> _pickStartTime(BuildContext context) async {
    final picked = await AppDateTimePickerHelper.pick24HourTime(
      context,
      initialTime: startTime,
      primaryColor: primaryColor,
    );
    if (picked != null) {
      onStartTimeChanged(picked);
      onEndTimeChanged(TimeOfDay(hour: (picked.hour + 1) % 24, minute: picked.minute));
    }
  }

  Future<void> _pickEndTime(BuildContext context) async {
    final picked = await AppDateTimePickerHelper.pick24HourTime(
      context,
      initialTime: endTime,
      primaryColor: primaryColor,
    );
    if (picked != null) onEndTimeChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final String dateStr = CalendarMatrixHelper.formatThaiShortDate(date);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          // 📅 แถวบน: วันที่ + สลับตลอดวัน
          Row(
            children: [
              GestureDetector(
                onTap: () => _pickDate(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: colors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_today_rounded, size: 14, color: primaryColor),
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
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () => onAllDayChanged(!isAllDay),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'ตลอดวัน',
                          style: TextStyle(
                            fontFamily: 'Prompt',
                            fontSize: 11,
                            color: isAllDay ? primaryColor : colors.textSecondary,
                            fontWeight: isAllDay ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Transform.scale(
                          scale: 0.75,
                          child: Switch(
                            value: isAllDay,
                            onChanged: onAllDayChanged,
                            activeThumbColor: primaryColor,
                            activeTrackColor: primaryColor.withValues(alpha: 0.35),
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: colors.border,
                            trackOutlineColor: WidgetStateProperty.resolveWith((states) {
                              if (states.contains(WidgetState.selected)) {
                                return Colors.transparent;
                              }
                              return colors.border;
                            }),
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ⏰ แถวล่าง: เวลาเริ่มต้น - สิ้นสุด (ซ่อนถ้าเลือกตลอดวัน)
          if (!isAllDay) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.access_time_rounded, size: 14, color: primaryColor),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => _pickStartTime(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: colors.background,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: colors.border),
                    ),
                    child: Text(
                      _formatTime(startTime),
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text('-', style: TextStyle(color: colors.textSecondary, fontWeight: FontWeight.bold)),
                ),
                GestureDetector(
                  onTap: () => _pickEndTime(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: colors.background,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: colors.border),
                    ),
                    child: Text(
                      _formatTime(endTime),
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      _calculateDurationString(startTime, endTime),
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 10.5,
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ],

          // 🔁 แถวที่ 3 (ใหม่): การทำซ้ำอัจฉริยะ (Dedicated Recurrence Row - แสดงเสมอ ไม่ถูกซ่อนเมื่อเปิดตลอดวัน)
          if (onRecurrenceRuleChanged != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: SmartRecurrenceSelector(
                    baseDate: date,
                    rule: recurrenceRule ?? EventRecurrenceRule.none(),
                    onChanged: onRecurrenceRuleChanged!,
                    primaryColor: primaryColor,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}