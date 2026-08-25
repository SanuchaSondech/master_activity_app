import 'package:flutter/material.dart';
import '../../utils/calendar_matrix_helper.dart';
import 'month_year_picker_modal.dart';

/// 📌 แถบ Header ของปฏิทินหลัก (< เดือน/ปี >, ปุ่ม Today, ปุ่ม Select More)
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
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
      child: Row(
        children: [
          // ⬅️ ปุ่มเลื่อนเดือนก่อนหน้า
          IconButton(
            onPressed: onPreviousMonth,
            icon: const Icon(Icons.chevron_left_rounded, size: 28),
            color: const Color(0xFF3D405B),
            visualDensity: VisualDensity.compact,
            tooltip: 'เดือนก่อนหน้า',
          ),

          // 📅 ชื่อเดือนและปี (เช่น "สิงหาคม 2569")
          GestureDetector(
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
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF3D405B),
              ),
            ),
          ),

          // ➡️ ปุ่มเลื่อนเดือนถัดไป
          IconButton(
            onPressed: onNextMonth,
            icon: const Icon(Icons.chevron_right_rounded, size: 28),
            color: const Color(0xFF3D405B),
            visualDensity: VisualDensity.compact,
            tooltip: 'เดือนถัดไป',
          ),

          const Spacer(),

          // 📍 ปุ่ม "Today (วันนี้)" - สีส้ม Secondary เข้าคู่กับช่อง Today ด้านล่าง
          TextButton(
            onPressed: onToday,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: const Size(50, 30),
              backgroundColor: const Color(0xFFFAF6EE),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: Color(0xFFE07A5F), width: 1.2), // กรอบสีส้ม
              ),
            ),
            child: const Text(
              'Today',
              style: TextStyle(
                fontFamily: 'Prompt',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFFE07A5F), // ตัวหนังสือสีส้ม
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
            icon: const Icon(Icons.tune_rounded, size: 20),
            color: const Color(0xFF3D405B),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFFAF6EE),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: Color(0xFFE5DDD3), width: 1),
              ),
              padding: const EdgeInsets.all(6),
              minimumSize: const Size(32, 32),
            ),
            tooltip: 'เลือกเดือนและปี',
          ),
        ],
      ),
    );
  }
}
