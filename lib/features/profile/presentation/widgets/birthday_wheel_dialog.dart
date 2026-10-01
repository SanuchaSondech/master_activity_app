import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// 🎡 Modal Bottom Sheet สำหรับเลือกวันเกิดด้วยวงล้อเลื่อนแบบ 3 คอลัมน์ (วัน / เดือน / ปี พ.ศ.)
/// ถอดรหัสเป๊ะ 1:1 จากดีไซน์เดิมของระบบ (MonthYearPickerModal / Cupertino Date Wheel)
/// เลื่อนขึ้นมาจากด้านล่างแบบ Bottom Sheet พร้อมปุ่ม "ยกเลิก" และ "ตกลง" ด้านบน
class BirthdayWheelDialog extends StatefulWidget {
  final DateTime? initialDate;

  const BirthdayWheelDialog({
    super.key,
    this.initialDate,
  });

  static Future<DateTime?> show(
    BuildContext context, {
    DateTime? initialDate,
  }) {
    return showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => BirthdayWheelDialog(
        initialDate: initialDate,
      ),
    );
  }

  @override
  State<BirthdayWheelDialog> createState() => _BirthdayWheelDialogState();
}

class _BirthdayWheelDialogState extends State<BirthdayWheelDialog> {
  late int selectedDay;
  late int selectedMonth; // 1 - 12
  late int selectedYear; // ค.ศ.

  late FixedExtentScrollController _dayController;
  late FixedExtentScrollController _monthController;
  late FixedExtentScrollController _yearController;

  static const List<String> thaiMonths = [
    'มกราคม',
    'กุมภาพันธ์',
    'มีนาคม',
    'เมษายน',
    'พฤษภาคม',
    'มิถุนายน',
    'กรกฎาคม',
    'สิงหาคม',
    'กันยายน',
    'ตุลาคม',
    'พฤศจิกายน',
    'ธันวาคม',
  ];

  final int minYear = 1940;
  final int maxYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    final init = widget.initialDate ?? DateTime(2000, 1, 1);
    selectedDay = init.day;
    selectedMonth = init.month;
    selectedYear = init.year;

    _dayController = FixedExtentScrollController(initialItem: selectedDay - 1);
    _monthController = FixedExtentScrollController(initialItem: selectedMonth - 1);
    _yearController = FixedExtentScrollController(initialItem: selectedYear - minYear);
  }

  @override
  void dispose() {
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  int _daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  @override
  Widget build(BuildContext context) {
    final maxDays = _daysInMonth(selectedYear, selectedMonth);

    return Container(
      height: 330,
      decoration: const BoxDecoration(
        color: Color(0xFFFFFDF7), // Warm Off-White ผิวกระดาษนุ่ม
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          // 🪵 แถบหัวด้านบน พร้อมปุ่ม "ยกเลิก" - "เลือกวันเกิด" - "ตกลง"
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Navigator.pop(context);
                  },
                  child: Text(
                    'ยกเลิก',
                    style: GoogleFonts.prompt(
                      fontSize: 16,
                      color: const Color(0xFF8D99AE),
                    ),
                  ),
                ),
                Text(
                  'เลือกวันเกิด',
                  style: GoogleFonts.prompt(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF3D405B),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    final validDay = selectedDay.clamp(1, maxDays);
                    final date = DateTime(selectedYear, selectedMonth, validDay);
                    Navigator.pop(context, date);
                  },
                  child: Text(
                    'ตกลง',
                    style: GoogleFonts.prompt(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFE07A5F),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFE5DDD3)),

          // 🎡 วงล้อเลื่อน 3 คอลัมน์ (วัน | เดือน | ปี พ.ศ.)
          Expanded(
            child: Row(
              children: [
                // 1. วันที่ (1 - 31)
                Expanded(
                  flex: 2,
                  child: CupertinoPicker(
                    scrollController: _dayController,
                    itemExtent: 44,
                    selectionOverlay: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE07A5F).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onSelectedItemChanged: (index) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        selectedDay = index + 1;
                      });
                    },
                    children: List.generate(maxDays, (index) {
                      final day = index + 1;
                      return Center(
                        child: Text(
                          '$day',
                          style: GoogleFonts.prompt(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF3D405B),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                // 2. เดือน (12 เดือนภาษาไทย)
                Expanded(
                  flex: 3,
                  child: CupertinoPicker(
                    scrollController: _monthController,
                    itemExtent: 44,
                    selectionOverlay: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE07A5F).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onSelectedItemChanged: (index) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        selectedMonth = index + 1;
                        final newMax = _daysInMonth(selectedYear, selectedMonth);
                        if (selectedDay > newMax) {
                          selectedDay = newMax;
                        }
                      });
                    },
                    children: thaiMonths.map((m) {
                      return Center(
                        child: Text(
                          m,
                          style: GoogleFonts.prompt(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF3D405B),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // 3. ปี พ.ศ. (ปี ค.ศ. + 543)
                Expanded(
                  flex: 2,
                  child: CupertinoPicker(
                    scrollController: _yearController,
                    itemExtent: 44,
                    selectionOverlay: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE07A5F).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onSelectedItemChanged: (index) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        selectedYear = minYear + index;
                        final newMax = _daysInMonth(selectedYear, selectedMonth);
                        if (selectedDay > newMax) {
                          selectedDay = newMax;
                        }
                      });
                    },
                    children: List.generate(maxYear - minYear + 1, (index) {
                      final year = minYear + index;
                      final thaiYear = year + 543;
                      return Center(
                        child: Text(
                          '$thaiYear',
                          style: GoogleFonts.prompt(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF3D405B),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
