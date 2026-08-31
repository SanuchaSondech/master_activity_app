import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../models/holiday_model.dart';
import '../../utils/app_assets.dart';
import '../../utils/calendar_matrix_helper.dart';
import 'calendar_header.dart';

/// 📅 Core Master Calendar (แม่แบบ UI บริสุทธิ์สำหรับปฏิทิน Matrix 7x6)
/// ทำหน้าที่แสดงผลตามข้อมูลที่ส่งเข้ามา โดยไม่ผูกติดกับ State หรือ Service ใด ๆ
class CoreMasterCalendar extends StatelessWidget {
  final DateTime focusedMonth;                      // เดือนที่กำลังดู
  final DateTime selectedDate;                     // วันที่กำลังเลือก (Focus)
  final List<Holiday> holidays;                    // รายการวันหยุด
  final VoidCallback onPreviousMonth;              // คำสั่งเมื่อกด <
  final VoidCallback onNextMonth;                  // คำสั่งเมื่อกด >
  final VoidCallback onToday;                      // คำสั่งเมื่อกด Today
  final ValueChanged<DateTime> onMonthYearSelected;// คำสั่งเมื่อเลือกจาก Modal
  final ValueChanged<DateTime> onDateSelected;     // คำสั่งเมื่อแตะเลือกวันที่ในตาราง

  const CoreMasterCalendar({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    this.holidays = const [],
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onToday,
    required this.onMonthYearSelected,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    // 🧮 คำนวณตาราง 42 ช่อง (6 แถว x 7 คอลัมน์) O(1)
    final List<CalendarDayCell> cells = CalendarMatrixHelper.generateMonthMatrix(focusedMonth);
    final DateTime today = DateTime.now();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7), // กระดาษโทนอุ่น (Warm Off-White)
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5DDD3), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // =================================================================
          // 📌 1. ส่วน Header (< สิงหาคม 2569 >, ปุ่ม Today, ปุ่ม Select More)
          // =================================================================
          CalendarHeader(
            focusedMonth: focusedMonth,
            onPreviousMonth: onPreviousMonth,
            onNextMonth: onNextMonth,
            onToday: onToday,
            onMonthYearSelected: onMonthYearSelected,
          ),

          const SizedBox(height: 8),

          // =================================================================
          // 🗓️ 2. แถวชื่อวันในสัปดาห์ (อา จ อ พ พฤ ศ ส)
          // =================================================================
          Row(
            children: List.generate(7, (index) {
              final isSunday = (index == 0);
              final isSaturday = (index == 6);

              return Expanded(
                child: Center(
                  child: Text(
                    CalendarMatrixHelper.thaiWeekdaysShort[index],
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isSunday
                          ? const Color(0xFFE07A5F) // สีส้มอมแดงวันอาทิตย์
                          : isSaturday
                              ? const Color(0xFF81B29A) // สีเขียว Sage วันเสาร์
                              : const Color(0xFF8D99AE), // สีเทาปกติ
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 6),
          const Divider(height: 1, color: Color(0xFFF0ECE3)),
          const SizedBox(height: 6),

          // =================================================================
          // 📐 3. ตาราง Matrix 6 แถว x 7 คอลัมน์ (42 ช่องคงที่)
          // =================================================================
          Column(
            children: List.generate(6, (rowIndex) {
              return Row(
                children: List.generate(7, (colIndex) {
                  final cellIndex = rowIndex * 7 + colIndex;
                  final cell = cells[cellIndex];

                  final bool isToday = cell.isSameDay(today);
                  final bool isSelected = cell.isSameDay(selectedDate);
                  final Holiday? holiday = _findHolidayForDate(cell.date);
                  final bool isSunday = (colIndex == 0);

                  return Expanded(
                    child: _buildDayCell(
                      cell: cell,
                      isToday: isToday,
                      isSelected: isSelected,
                      isSunday: isSunday,
                      holiday: holiday,
                    ),
                  );
                }),
              );
            }),
          ),
        ],
      ),
    );
  }

  /// 🔍 ค้นหาวันหยุดสำหรับวันที่ระบุ
  Holiday? _findHolidayForDate(DateTime date) {
    for (final h in holidays) {
      if (h.date.year == date.year && h.date.month == date.month && h.date.day == date.day) {
        return h;
      }
    }
    return null;
  }

  /// 📦 สร้างแต่ละช่องวันที่ (Cell Renderer)
  Widget _buildDayCell({
    required CalendarDayCell cell,
    required bool isToday,
    required bool isSelected,
    required bool isSunday,
    Holiday? holiday,
  }) {
    // 🎨 1. กรอบระดับ Item ทั้งช่อง (สำหรับวันที่เลือก isSelected):
    // ถ้าเป็นวันที่เลือก -> จะมีกรอบล้อมรอบทั้ง Item ตามแบบเลข 30 ในภาพตัวอย่าง
    BoxDecoration cellDecoration;
    if (isSelected) {
      cellDecoration = BoxDecoration(
        color: const Color(0xFFFFF8F5), // พื้นหลังนวลส้มอ่อน
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFE07A5F), // กรอบสีส้มรอบทั้ง item
          width: 1.8,
        ),
      );
    } else {
      cellDecoration = const BoxDecoration(color: Colors.transparent);
    }

    // 🎨 2. กำหนดสีตัวหนังสือของวันที่ปกติ
    Color textColor;
    if (!cell.isCurrentMonth) {
      textColor = const Color(0xFFC7BEB5); // วันเดือนก่อนหน้า/ถัดไป (สีจาง)
    } else if (isSelected) {
      textColor = const Color(0xFFE07A5F); // วันที่เลือก (ตัวเลขสีส้มเข้มเข้ากับกรอบ)
    } else if (holiday != null || isSunday) {
      textColor = const Color(0xFFD64545); // วันหยุด/วันอาทิตย์: สีแดง
    } else {
      textColor = const Color(0xFF3D405B); // วันธรรมดา: สีกรมท่าชาร์โคล
    }

    // 🎨 3. การแสดงผลตัวเลข (สำหรับวันนี้ isToday จะใส่กรอบ/แบดจ์เฉพาะตัวเลขตามแบบเลข 31 ในภาพ):
    Widget numberWidget;
    if (isToday) {
      numberWidget = Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFE07A5F), // แบดจ์ทึบเฉพาะรอบตัวเลข
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          '${cell.date.day}',
          style: const TextStyle(
            fontFamily: 'Prompt',
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white, // ตัวหนังสือสีขาวบนแบดจ์
          ),
        ),
      );
    } else {
      numberWidget = Text(
        '${cell.date.day}',
        style: TextStyle(
          fontFamily: 'Prompt',
          fontSize: 13,
          fontWeight: (isSelected || holiday != null)
              ? FontWeight.bold
              : FontWeight.w500,
          color: textColor,
        ),
      );
    }

    return GestureDetector(
      onTap: () => onDateSelected(cell.date),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 44,
        margin: const EdgeInsets.all(2.0),
        decoration: cellDecoration,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🔢 ตัวเลขวันที่ (ถ้าเป็นวันนี้จะมีกรอบเฉพาะตัวเลข)
            numberWidget,

            const SizedBox(height: 2),

            // 🛑 ป้ายหยุดจราจรน่ารัก (Cute Holiday Stop Sign SVG) สำหรับวันหยุดนักขัตฤกษ์
            if (holiday != null && cell.isCurrentMonth)
              SizedBox(
                width: 11,
                height: 11,
                child: SvgPicture.asset(
                  AppAssets.holidayStopSvg,
                  fit: BoxFit.contain,
                ),
              )
            else
              const SizedBox(height: 11), // เว้นระยะให้ตัวเลขทุกช่องอยู่ระนาบเดียวกันเป๊ะ
          ],
        ),
      ),
    );
  }
}
