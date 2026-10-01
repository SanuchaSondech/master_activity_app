import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../../models/event_recurrence_rule.dart';
import '../../utils/app_date_time_picker.dart';

/// 🔁 คอมโพเนนต์เลือกการทำซ้ำของกิจกรรม (Smart Recurrence Selector)
/// ออกแบบตาม Cozy Timber Craft มี Dedicated Row ชัดเจน
/// รองรับทั้ง Fast Path (แตะแล้วจบ) และ Progressive Disclosure (กดค้าง/เลือกเงื่อนไขสิ้นสุด)
class SmartRecurrenceSelector extends StatelessWidget {
  final DateTime baseDate;
  final EventRecurrenceRule rule;
  final ValueChanged<EventRecurrenceRule> onChanged;
  final Color primaryColor;

  const SmartRecurrenceSelector({
    super.key,
    required this.baseDate,
    required this.rule,
    required this.onChanged,
    this.primaryColor = const Color(0xFFE07A5F),
  });

  /// แสดงเมนูเลือกความถี่ (Fast Path)
  void _showFrequencyMenu(BuildContext context) {
    HapticFeedback.lightImpact();
    final colors = context.colors;

    final frequencies = [
      RecurrenceFrequency.none,
      RecurrenceFrequency.daily,
      RecurrenceFrequency.weekly,
      RecurrenceFrequency.monthly,
      RecurrenceFrequency.yearly,
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            border: Border.all(color: colors.border),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: colors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Icon(Icons.repeat_rounded, size: 18, color: primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      'การทำซ้ำของกิจกรรม',
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...frequencies.map((freq) {
                  final isSelected = rule.frequency == freq;
                  final tempRule = rule.copyWith(frequency: freq);
                  final label = tempRule.getSmartLabel(baseDate);

                  return InkWell(
                    onTap: () {
                      Navigator.pop(ctx);
                      HapticFeedback.selectionClick();
                      onChanged(rule.copyWith(
                        frequency: freq,
                        endType: freq == RecurrenceFrequency.none
                            ? RecurrenceEndType.forever
                            : rule.endType,
                      ));
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      margin: const EdgeInsets.only(bottom: 4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? primaryColor.withValues(alpha: 0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                            size: 18,
                            color: isSelected ? primaryColor : colors.textDisabled,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              label,
                              style: TextStyle(
                                fontFamily: 'Prompt',
                                fontSize: 13.5,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? primaryColor : colors.textPrimary,
                              ),
                            ),
                          ),
                          if (freq != RecurrenceFrequency.none)
                            Text(
                              freq == RecurrenceFrequency.daily
                                  ? 'ทุกวัน'
                                  : freq == RecurrenceFrequency.weekly
                                      ? 'สัปดาห์ละครั้ง'
                                      : freq == RecurrenceFrequency.monthly
                                          ? 'เดือนละครั้ง'
                                          : 'ปีละครั้ง',
                              style: TextStyle(
                                fontFamily: 'Prompt',
                                fontSize: 11,
                                color: colors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  /// แสดงเมนูตั้งค่าเงื่อนไขสิ้นสุด (Progressive Disclosure / Long Press)
  void _showEndConditionSheet(BuildContext context) {
    HapticFeedback.mediumImpact();
    final colors = context.colors;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                border: Border.all(color: colors.border),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: colors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Icon(Icons.event_repeat_rounded, size: 18, color: primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'เงื่อนไขการสิ้นสุดทำซ้ำ',
                          style: TextStyle(
                            fontFamily: 'Prompt',
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // 1. ตลอดไป (Forever)
                    _buildEndOptionTile(
                      context: context,
                      title: 'ตลอดไป (ไม่มีกำหนด)',
                      isSelected: rule.endType == RecurrenceEndType.forever,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onChanged(rule.copyWith(
                          endType: RecurrenceEndType.forever,
                          clearUntilDate: true,
                        ));
                        Navigator.pop(ctx);
                      },
                    ),

                    // 2. ระบุจำนวนครั้ง (Count)
                    _buildEndOptionTile(
                      context: context,
                      title: 'ตามจำนวนครั้งที่กำหนด (${rule.count ?? 10} ครั้ง)',
                      isSelected: rule.endType == RecurrenceEndType.count,
                      trailing: rule.endType == RecurrenceEndType.count
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildStepperBtn(
                                  icon: Icons.remove_rounded,
                                  onPressed: () {
                                    final current = rule.count ?? 10;
                                    if (current > 1) {
                                      final newRule = rule.copyWith(count: current - 1);
                                      onChanged(newRule);
                                      setSheetState(() {});
                                    }
                                  },
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  child: Text(
                                    '${rule.count ?? 10}',
                                    style: TextStyle(
                                      fontFamily: 'Prompt',
                                      fontWeight: FontWeight.bold,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                                _buildStepperBtn(
                                  icon: Icons.add_rounded,
                                  onPressed: () {
                                    final current = rule.count ?? 10;
                                    if (current < 999) {
                                      final newRule = rule.copyWith(count: current + 1);
                                      onChanged(newRule);
                                      setSheetState(() {});
                                    }
                                  },
                                ),
                              ],
                            )
                          : null,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        final newRule = rule.copyWith(
                          endType: RecurrenceEndType.count,
                          count: rule.count ?? 10,
                          clearUntilDate: true,
                        );
                        onChanged(newRule);
                        setSheetState(() {});
                      },
                    ),

                    // 3. จนถึงวันที่... (Until Date)
                    _buildEndOptionTile(
                      context: context,
                      title: rule.untilDate != null
                          ? 'จนถึง ${rule.getCollapsedSummary(baseDate).split('(').last.replaceAll(')', '')}'
                          : 'จนถึงวันที่ระบุ...',
                      isSelected: rule.endType == RecurrenceEndType.untilDate,
                      trailing: Icon(Icons.calendar_month_rounded, size: 18, color: primaryColor),
                      onTap: () async {
                        HapticFeedback.selectionClick();
                        final initial = rule.untilDate ??
                            DateTime(baseDate.year, baseDate.month + 3, baseDate.day);
                        final picked = await AppDateTimePickerHelper.pickThaiDate(
                          context,
                          initialDate: initial,
                          firstDate: baseDate,
                          primaryColor: primaryColor,
                        );
                        if (picked != null) {
                          onChanged(rule.copyWith(
                            endType: RecurrenceEndType.untilDate,
                            untilDate: picked,
                          ));
                          if (ctx.mounted) Navigator.pop(ctx);
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEndOptionTile({
    required BuildContext context,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: isSelected ? Border.all(color: primaryColor.withValues(alpha: 0.35)) : null,
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              size: 18,
              color: isSelected ? primaryColor : colors.textDisabled,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'Prompt',
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? primaryColor : colors.textPrimary,
                ),
              ),
            ),
            ?trailing,
          ],
        ),

      ),
    );
  }

  Widget _buildStepperBtn({required IconData icon, required VoidCallback onPressed}) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: primaryColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 16, color: primaryColor),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isRecurring = rule.isRecurring;
    final smartLabel = rule.getSmartLabel(baseDate);

    return InkWell(
      onTap: () => _showFrequencyMenu(context),
      onLongPress: isRecurring ? () => _showEndConditionSheet(context) : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isRecurring ? primaryColor.withValues(alpha: 0.08) : colors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isRecurring ? primaryColor.withValues(alpha: 0.4) : colors.border,
            width: isRecurring ? 1.2 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isRecurring ? Icons.repeat_on_rounded : Icons.repeat_rounded,
              size: 14,
              color: isRecurring ? primaryColor : colors.textSecondary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                smartLabel,
                style: TextStyle(
                  fontFamily: 'Prompt',
                  fontSize: 12,
                  fontWeight: isRecurring ? FontWeight.bold : FontWeight.w500,
                  color: isRecurring ? primaryColor : colors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isRecurring) ...[
              const SizedBox(width: 4),
              GestureDetector(
                onTap: () => _showEndConditionSheet(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        rule.endType == RecurrenceEndType.forever
                            ? 'ตลอดไป'
                            : rule.endType == RecurrenceEndType.count
                                ? '${rule.count ?? 10} ครั้ง'
                                : 'ระบุวัน',
                        style: TextStyle(
                          fontFamily: 'Prompt',
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(Icons.keyboard_arrow_down_rounded, size: 12, color: primaryColor),
                    ],
                  ),
                ),
              ),
            ] else ...[
              const SizedBox(width: 4),
              Icon(Icons.keyboard_arrow_down_rounded, size: 14, color: colors.textSecondary),
            ],
          ],
        ),
      ),
    );
  }
}
