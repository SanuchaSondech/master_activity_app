import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../utils/calendar_matrix_helper.dart';

/// 🎡 Modal สำหรับเลือกเดือนและปีด้วยวงล้อเลื่อนแบบแยกกันอิสระ (Dual Wheel Picker)
class MonthYearPickerModal extends StatefulWidget {
  final DateTime initialDate;
  final ValueChanged<DateTime> onSelected;

  const MonthYearPickerModal({
    super.key,
    required this.initialDate,
    required this.onSelected,
  });

  /// ฟังก์ชันเปิด Modal จากล่างขึ้นมา
  static Future<void> show(
    BuildContext context, {
    required DateTime initialDate,
    required ValueChanged<DateTime> onSelected,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => MonthYearPickerModal(
        initialDate: initialDate,
        onSelected: onSelected,
      ),
    );
  }

  @override
  State<MonthYearPickerModal> createState() => _MonthYearPickerModalState();
}

class _MonthYearPickerModalState extends State<MonthYearPickerModal> {
  late int selectedMonth; // 1 - 12
  late int selectedYear;  // ค.ศ. (เช่น 2026)

  late FixedExtentScrollController _monthController;
  late FixedExtentScrollController _yearController;

  // ช่วงปีที่ให้เลือก (ย้อนหลัง 50 ปี - ล่วงหน้า 50 ปี)
  final int minYear = 2000;
  final int maxYear = 2060;

  @override
  void initState() {
    super.initState();
    selectedMonth = widget.initialDate.month;
    selectedYear = widget.initialDate.year;

    _monthController = FixedExtentScrollController(initialItem: selectedMonth - 1);
    _yearController = FixedExtentScrollController(initialItem: selectedYear - minYear);
  }

  @override
  void dispose() {
    _monthController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 320,
      decoration: const BoxDecoration(
        color: Color(0xFFFFFDF7), // Warm Off-White
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          // 🪵 แถบหัวด้านบน พร้อมปุ่ม ยกเลิก / ตกลง
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'ยกเลิก',
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 16,
                      color: Color(0xFF8D99AE),
                    ),
                  ),
                ),
                const Text(
                  'เลือกเดือนและปี',
                  style: TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3D405B),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    final newDate = DateTime(selectedYear, selectedMonth, 1);
                    widget.onSelected(newDate);
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'ตกลง',
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE07A5F),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFE5DDD3)),

          // 🎡 วงล้อเลื่อน 2 ฝั่ง (ซ้าย: เดือน | ขวา: ปี พ.ศ.)
          Expanded(
            child: Row(
              children: [
                // 1. วงล้อเลือกเดือน
                Expanded(
                  flex: 3,
                  child: CupertinoPicker(
                    scrollController: _monthController,
                    itemExtent: 44,
                    selectionOverlay: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE07A5F).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onSelectedItemChanged: (index) {
                      setState(() {
                        selectedMonth = index + 1;
                      });
                    },
                    children: CalendarMatrixHelper.thaiMonths.map((m) {
                      return Center(
                        child: Text(
                          m,
                          style: const TextStyle(
                            fontFamily: 'Prompt',
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF3D405B),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // 2. วงล้อเลือกปี พ.ศ.
                Expanded(
                  flex: 2,
                  child: CupertinoPicker(
                    scrollController: _yearController,
                    itemExtent: 44,
                    selectionOverlay: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE07A5F).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onSelectedItemChanged: (index) {
                      setState(() {
                        selectedYear = minYear + index;
                      });
                    },
                    children: List.generate(maxYear - minYear + 1, (index) {
                      final year = minYear + index;
                      final thaiYear = year + 543;
                      return Center(
                        child: Text(
                          '$thaiYear',
                          style: const TextStyle(
                            fontFamily: 'Prompt',
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF3D405B),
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
