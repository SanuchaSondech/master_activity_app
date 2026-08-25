import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../models/holiday_model.dart';
import '../../services/holiday_service.dart';
import '../../utils/app_assets.dart';
import '../../utils/calendar_matrix_helper.dart';
import 'calendar_header.dart';

/// 📅 Core Master Calendar (คอมโพเนนต์แกนกลางสำหรับปฏิทิน Matrix 7x6)
class CoreMasterCalendar extends StatefulWidget {
  final DateTime? initialDate;
  final ValueChanged<DateTime>? onDateSelected;

  const CoreMasterCalendar({
    super.key,
    this.initialDate,
    this.onDateSelected,
  });

  @override
  State<CoreMasterCalendar> createState() => _CoreMasterCalendarState();
}

class _CoreMasterCalendarState extends State<CoreMasterCalendar> {
  late DateTime focusedMonth;
  late DateTime selectedDate;

  List<Holiday> holidays = [];
  bool isLoadingHolidays = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDate ?? DateTime.now();
    focusedMonth = DateTime(initial.year, initial.month, 1);
    selectedDate = DateTime(initial.year, initial.month, initial.day);
    _loadHolidays(focusedMonth.year);
  }

  /// 🌐 ดึงวันหยุดนักขัตฤกษ์ผ่าน HolidayService (Hybrid API + Cache)
  Future<void> _loadHolidays(int year) async {
    setState(() => isLoadingHolidays = true);
    final data = await HolidayService.instance.getHolidays(year);
    if (mounted) {
      setState(() {
        holidays = data;
        isLoadingHolidays = false;
      });
    }
  }

  void _onPreviousMonth() {
    setState(() {
      focusedMonth = DateTime(focusedMonth.year, focusedMonth.month - 1, 1);
    });
    _loadHolidays(focusedMonth.year);
  }

  void _onNextMonth() {
    setState(() {
      focusedMonth = DateTime(focusedMonth.year, focusedMonth.month + 1, 1);
    });
    _loadHolidays(focusedMonth.year);
  }

  void _onToday() {
    final now = DateTime.now();
    setState(() {
      focusedMonth = DateTime(now.year, now.month, 1);
      selectedDate = DateTime(now.year, now.month, now.day);
    });
    widget.onDateSelected?.call(selectedDate);
    _loadHolidays(focusedMonth.year);
  }

  void _onMonthYearSelected(DateTime newDate) {
    setState(() {
      focusedMonth = DateTime(newDate.year, newDate.month, 1);
    });
    _loadHolidays(focusedMonth.year);
  }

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
            onPreviousMonth: _onPreviousMonth,
            onNextMonth: _onNextMonth,
            onToday: _onToday,
            onMonthYearSelected: _onMonthYearSelected,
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
                  final Holiday? holiday = HolidayService.instance.getHolidayForDate(cell.date, holidays);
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

  /// 📦 สร้างแต่ละช่องวันที่ (Cell Renderer)
  Widget _buildDayCell({
    required CalendarDayCell cell,
    required bool isToday,
    required bool isSelected,
    required bool isSunday,
    Holiday? holiday,
  }) {
    // 🎨 1. การกำหนดสีพื้นหลังและการตกแต่งช่อง (Decoration):
    BoxDecoration cellDecoration;
    if (isSelected) {
      // 🌟 [onSelect] Primary สีส้ม: ถมพื้นหลังสีส้มเต็มช่อง โดดเด่น ชัดเจน
      cellDecoration = BoxDecoration(
        color: const Color(0xFFE07A5F), // Primary สีส้ม
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33E07A5F),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      );
    } else if (isToday) {
      // 📍 [Today] Secondary สีส้ม: พื้นหลังกระดาษอ่อน + กรอบสีส้มสีเดียวกับปุ่ม Today ด้านบน!
      cellDecoration = BoxDecoration(
        color: const Color(0xFFFAF6EE),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE07A5F), width: 1.5), // กรอบสีส้มเดียวกับปุ่ม Today
      );
    } else {
      // วันปกติ: โปร่งใส
      cellDecoration = const BoxDecoration(color: Colors.transparent);
    }

    // 🎨 2. การกำหนดสีตัวเลขวันที่ (Text Color):
    Color textColor;
    if (!cell.isCurrentMonth) {
      textColor = const Color(0xFFC7BEB5); // วันเดือนก่อนหน้า/ถัดไป (สีจาง)
    } else if (isSelected) {
      textColor = Colors.white; // วันที่ถูกเลือก (onSelect): ตัวเลขสีขาว คมชัดบนพื้นส้ม Primary
    } else if (isToday) {
      textColor = const Color(0xFFE07A5F); // วันนี้ (Today): ตัวเลขสีส้ม สีเดียวกับปุ่ม Today ด้านบน!
    } else if (holiday != null || isSunday) {
      textColor = const Color(0xFFD64545); // วันหยุด/วันอาทิตย์: สีแดง
    } else {
      textColor = const Color(0xFF3D405B); // วันธรรมดา: สีกรมท่าชาร์โคล
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedDate = cell.date;
          // ถ้าแตะวันของเดือนอื่น ให้สลับโฟกัสเดือนตามอัตโนมัติ
          if (!cell.isCurrentMonth) {
            focusedMonth = DateTime(cell.date.year, cell.date.month, 1);
          }
        });
        widget.onDateSelected?.call(selectedDate);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 44,
        margin: const EdgeInsets.all(2.0),
        decoration: cellDecoration,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🔢 ตัวเลขวันที่
            Text(
              '${cell.date.day}',
              style: TextStyle(
                fontFamily: 'Prompt',
                fontSize: 13,
                fontWeight: (isToday || isSelected || holiday != null)
                    ? FontWeight.bold
                    : FontWeight.w500,
                color: textColor,
              ),
            ),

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
