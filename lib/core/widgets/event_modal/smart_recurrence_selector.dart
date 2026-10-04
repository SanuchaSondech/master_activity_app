import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../../models/event_recurrence_rule.dart';
import '../../utils/app_date_time_picker.dart';

/// 🔁 คอมโพเนนต์เลือกการทำซ้ำของกิจกรรม (Smart Recurrence Selector)
/// ออกแบบเป็น Dropdown กะทัดรัด (แทนที่ตัวนับชม. ในแถวเวลา)
/// แสดงผลแบบ Popup Menu Cozy สไตล์ไม้ พร้อมตัวเลือกเงื่อนไขสิ้นสุดในที่เดียว
class SmartRecurrenceSelector extends StatelessWidget {
  final DateTime baseDate;
  final EventRecurrenceRule rule;
  final ValueChanged<EventRecurrenceRule> onChanged;
  final Color primaryColor;
  final bool isCompact;

  const SmartRecurrenceSelector({
    super.key,
    required this.baseDate,
    required this.rule,
    required this.onChanged,
    this.primaryColor = const Color(0xFFE07A5F),
    this.isCompact = true,
  });

  /// แสดง Dropdown เมนูแบบ Popup Anchor ตรงปุ่ม
  void _showDropdownMenu(BuildContext context) {
    HapticFeedback.lightImpact();
    final colors = context.colors;
    final RenderBox? button = context.findRenderObject() as RenderBox?;
    final RenderBox? overlay = Overlay.of(context).context.findRenderObject() as RenderBox?;

    if (button == null || overlay == null) return;

    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(button.size.bottomRight(Offset.zero), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    final frequencies = [
      RecurrenceFrequency.none,
      RecurrenceFrequency.daily,
      RecurrenceFrequency.weekly,
      RecurrenceFrequency.monthly,
      RecurrenceFrequency.yearly,
    ];

    showMenu<dynamic>(
      context: context,
      position: position,
      color: colors.surface,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.border),
      ),
      items: [
        ...frequencies.map((freq) {
          final isSelected = rule.frequency == freq;
          final tempRule = rule.copyWith(frequency: freq);
          final label = tempRule.getSmartLabel(baseDate);

          return PopupMenuItem<RecurrenceFrequency>(
            value: freq,
            height: 38,
            child: Row(
              children: [
                Icon(
                  isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  size: 16,
                  color: isSelected ? primaryColor : colors.textDisabled,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 12.5,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? primaryColor : colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        if (rule.isRecurring) ...[
          const PopupMenuDivider(height: 1),
          PopupMenuItem<String>(
            value: 'configure_end',
            height: 38,
            child: Row(
              children: [
                Icon(Icons.tune_rounded, size: 16, color: primaryColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'ตั้งค่าเงื่อนไขสิ้นสุด...',
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, size: 16, color: primaryColor),
              ],
            ),
          ),
        ],
      ],
    ).then((selected) {
      if (selected == null) return;
      if (selected is RecurrenceFrequency) {
        HapticFeedback.selectionClick();
        onChanged(rule.copyWith(
          frequency: selected,
          endType: selected == RecurrenceFrequency.none
              ? RecurrenceEndType.forever
              : rule.endType,
        ));
      } else if (selected == 'configure_end') {
        if (context.mounted) {
          _showEndConditionSheet(context);
        }
      }
    });
  }

  /// แสดงเมนูตั้งค่าเงื่อนไขสิ้นสุด (เมื่อเลือกความถี่แล้ว)
  void _showEndConditionSheet(BuildContext context) {
    HapticFeedback.mediumImpact();
    final colors = context.colors;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        var activeRule = rule;
        final countTextController = TextEditingController(text: '${activeRule.count ?? 10}');
        final countFocusNode = FocusNode();

        return StatefulBuilder(
          builder: (context, setSheetState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;
            return AnimatedPadding(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              padding: EdgeInsets.only(bottom: bottomInset),
              child: Container(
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
                        isSelected: activeRule.endType == RecurrenceEndType.forever,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          countFocusNode.unfocus();
                          final newRule = activeRule.copyWith(
                            endType: RecurrenceEndType.forever,
                            clearUntilDate: true,
                          );
                          activeRule = newRule;
                          onChanged(newRule);
                          Navigator.pop(ctx);
                        },
                      ),

                      // 2. ระบุจำนวนครั้ง (Count) - แสดงตัวเลขแบบพิมพ์ได้ในตัว พร้อมปุ่ม - และ +
                      _buildEndOptionTile(
                        context: context,
                        title: 'ตามจำนวนครั้ง (${activeRule.count ?? 10} ครั้ง)',
                        isSelected: activeRule.endType == RecurrenceEndType.count,
                        trailing: activeRule.endType == RecurrenceEndType.count
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildStepperBtn(
                                    icon: Icons.remove_rounded,
                                    onPressed: () {
                                      final current = activeRule.count ?? 10;
                                      if (current > 1) {
                                        final nextVal = current - 1;
                                        final newRule = activeRule.copyWith(count: nextVal);
                                        activeRule = newRule;
                                        countTextController.text = '$nextVal';
                                        onChanged(newRule);
                                        setSheetState(() {});
                                      }
                                    },
                                  ),
                                  const SizedBox(width: 4),
                                  Container(
                                    width: 44,
                                    height: 30,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: colors.background,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: countFocusNode.hasFocus
                                            ? primaryColor
                                            : primaryColor.withValues(alpha: 0.35),
                                        width: 1.2,
                                      ),
                                    ),
                                    child: TextField(
                                      controller: countTextController,
                                      focusNode: countFocusNode,
                                      textAlign: TextAlign.center,
                                      keyboardType: TextInputType.number,
                                      textInputAction: TextInputAction.done,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(3),
                                      ],
                                      style: TextStyle(
                                        fontFamily: 'Prompt',
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: primaryColor,
                                      ),
                                      decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                      onChanged: (text) {
                                        final val = int.tryParse(text);
                                        if (val != null && val >= 1 && val <= 999) {
                                          final newRule = activeRule.copyWith(count: val);
                                          activeRule = newRule;
                                          onChanged(newRule);
                                          setSheetState(() {});
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  _buildStepperBtn(
                                    icon: Icons.add_rounded,
                                    onPressed: () {
                                      final current = activeRule.count ?? 10;
                                      if (current < 999) {
                                        final nextVal = current + 1;
                                        final newRule = activeRule.copyWith(count: nextVal);
                                        activeRule = newRule;
                                        countTextController.text = '$nextVal';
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
                          final newRule = activeRule.copyWith(
                            endType: RecurrenceEndType.count,
                            count: activeRule.count ?? 10,
                            clearUntilDate: true,
                          );
                          activeRule = newRule;
                          onChanged(newRule);
                          setSheetState(() {});
                        },
                      ),

                    // 3. จนถึงวันที่... (Until Date)
                    _buildEndOptionTile(
                      context: context,
                      title: activeRule.untilDate != null
                          ? 'จนถึง ${activeRule.getCollapsedSummary(baseDate).split('(').last.replaceAll(')', '')}'
                          : 'จนถึงวันที่ระบุ...',
                      isSelected: activeRule.endType == RecurrenceEndType.untilDate,
                      trailing: Icon(Icons.calendar_month_rounded, size: 18, color: primaryColor),
                      onTap: () async {
                        HapticFeedback.selectionClick();
                        final initial = activeRule.untilDate ??
                            DateTime(baseDate.year, baseDate.month + 3, baseDate.day);
                        final picked = await AppDateTimePickerHelper.pickThaiDate(
                          context,
                          initialDate: initial,
                          firstDate: baseDate,
                          primaryColor: primaryColor,
                        );
                        if (picked != null) {
                          final newRule = activeRule.copyWith(
                            endType: RecurrenceEndType.untilDate,
                            untilDate: picked,
                          );
                          activeRule = newRule;
                          onChanged(newRule);
                          if (ctx.mounted) Navigator.pop(ctx);
                        }
                      },
                    ),
                  ],
                ),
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
      onTap: () => _showDropdownMenu(context),
      onLongPress: isRecurring ? () => _showEndConditionSheet(context) : null,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
        decoration: BoxDecoration(
          color: isRecurring ? primaryColor.withValues(alpha: 0.1) : colors.background,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isRecurring ? primaryColor.withValues(alpha: 0.5) : colors.border,
            width: isRecurring ? 1.2 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isRecurring ? Icons.repeat_on_rounded : Icons.repeat_rounded,
              size: 13,
              color: isRecurring ? primaryColor : colors.textSecondary,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 65),
                child: Text(
                  smartLabel,
                  style: TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 11,
                    fontWeight: isRecurring ? FontWeight.bold : FontWeight.w500,
                    color: isRecurring ? primaryColor : colors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (isRecurring) ...[
              const SizedBox(width: 3),
              GestureDetector(
                onTap: () => _showEndConditionSheet(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    rule.endType == RecurrenceEndType.forever
                        ? 'ตลอดไป'
                        : rule.endType == RecurrenceEndType.count
                            ? '${rule.count ?? 10}x'
                            : 'ระบุวัน',
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(width: 2),
            Icon(Icons.keyboard_arrow_down_rounded, size: 14, color: isRecurring ? primaryColor : colors.textSecondary),
          ],
        ),
      ),
    );
  }
}
