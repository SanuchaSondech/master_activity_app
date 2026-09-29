import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/base/app_theme_colors_extension.dart';
import '../../utils/calendar_matrix_helper.dart';
import 'month_year_picker_modal.dart';

/// 📌 แถบ Header ของปฏิทินหลัก (< เดือน/ปี > อยู่ซ้าย, ปุ่ม Today ชิดขวา)
/// รองรับ Vertical Slide + Fade Transition และปุ่มกดลูกศรย่อ-ดีด (Scale Squash 0.88)
class CalendarHeader extends StatelessWidget {
  final DateTime focusedMonth;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onToday;
  final ValueChanged<DateTime> onMonthYearSelected;

  const CalendarHeader({
    super.key,
    required this.focusedMonth,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onToday,
    required this.onMonthYearSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final String monthYearText = CalendarMatrixHelper.formatThaiMonthYear(focusedMonth);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // =================================================================
          // 👈 ฝั่งซ้าย: ปุ่มลูกศรย้อนหลัง + ชื่อเดือน/ปี + ปุ่มลูกศรถัดไป
          // =================================================================
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _CozyArrowButton(
                  onPressed: onPreviousMonth,
                  icon: Icons.chevron_left_rounded,
                  tooltip: 'เดือนก่อนหน้า',
                  color: colors.textPrimary,
                ),
                Flexible(
                  child: GestureDetector(
                    onTap: () {
                      MonthYearPickerModal.show(
                        context,
                        initialDate: focusedMonth,
                        onSelected: onMonthYearSelected,
                      );
                    },
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) {
                        final slide = Tween<Offset>(
                          begin: const Offset(0.0, 0.22),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          ),
                        );

                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: slide,
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        monthYearText,
                        key: ValueKey<String>(monthYearText),
                        style: TextStyle(
                          fontFamily: 'Prompt',
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
                _CozyArrowButton(
                  onPressed: onNextMonth,
                  icon: Icons.chevron_right_rounded,
                  tooltip: 'เดือนถัดไป',
                  color: colors.textPrimary,
                ),
              ],
            ),
          ),

          // =================================================================
          // 👉 ฝั่งขวา (ชิดขวา): ปุ่ม Today
          // =================================================================
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 📍 ปุ่ม "Today (วันนี้)"
              TextButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  onToday();
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  minimumSize: const Size(44, 28),
                  backgroundColor: colors.surfaceVariant,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                      color: colors.primary.withValues(alpha: 0.6),
                      width: 1.2,
                    ),
                  ),
                ),
                child: Text(
                  'Today',
                  style: TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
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

/// 🔘 ปุ่มลูกศรแบบตอบสนองแรงกด ยุบตัว (scale: 0.88, 100ms) แล้วดีดคืน (scale: 1.0, 100ms)
class _CozyArrowButton extends StatefulWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String tooltip;
  final Color color;

  const _CozyArrowButton({
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    required this.color,
  });

  @override
  State<_CozyArrowButton> createState() => _CozyArrowButtonState();
}

class _CozyArrowButtonState extends State<_CozyArrowButton> {
  double _scale = 1.0;

  void _onTapDown(TapDownDetails _) {
    setState(() => _scale = 0.88);
  }

  void _onTapUp(TapUpDetails _) {
    setState(() => _scale = 1.0);
    HapticFeedback.lightImpact();
    widget.onPressed();
  }

  void _onTapCancel() {
    setState(() => _scale = 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOutCubic,
          child: Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            child: Icon(widget.icon, size: 24, color: widget.color),
          ),
        ),
      ),
    );
  }
}

