import 'package:flutter/material.dart';
import '../../utils/calendar_matrix_helper.dart';
import 'month_year_picker_modal.dart';

/// 📌 แถบ Header ของปฏิทินหลัก (< เดือน/ปี > อยู่ซ้าย, ปุ่ม Today + Tune ชิดขวา)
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
                IconButton(
                  onPressed: onPreviousMonth,
                  icon: const Icon(Icons.chevron_left_rounded, size: 24),
                  color: const Color(0xFF3D405B),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'เดือนก่อนหน้า',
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
                    child: Text(
                      monthYearText,
                      style: const TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3D405B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onNextMonth,
                  icon: const Icon(Icons.chevron_right_rounded, size: 24),
                  color: const Color(0xFF3D405B),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'เดือนถัดไป',
                ),
              ],
            ),
          ),

          // =================================================================
          // 👉 ฝั่งขวา (ชิดขวา): ปุ่ม Today + ปุ่มเลือกเดือน/ปี (Tune)
          // =================================================================
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 📍 ปุ่ม "Today (วันนี้)"
              TextButton(
                onPressed: onToday,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  minimumSize: const Size(44, 28),
                  backgroundColor: const Color(0xFFFAF6EE),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: Color(0xFFE07A5F), width: 1.2),
                  ),
                ),
                child: const Text(
                  'Today',
                  style: TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE07A5F),
                  ),
                ),
              ),

              const SizedBox(width: 6),

              // 🎡 ปุ่มไอคอน "Select More" (เปิด Modal สองวงล้อ)
              IconButton(
                onPressed: () {
                  MonthYearPickerModal.show(
                    context,
                    initialDate: focusedMonth,
                    onSelected: onMonthYearSelected,
                  );
                },
                icon: const Icon(Icons.tune_rounded, size: 18),
                color: const Color(0xFF3D405B),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFFAF6EE),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: Color(0xFFE5DDD3), width: 1),
                  ),
                  padding: const EdgeInsets.all(4),
                  minimumSize: const Size(28, 28),
                ),
                tooltip: 'เลือกเดือนและปี',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
