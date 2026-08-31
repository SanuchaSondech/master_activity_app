import 'package:flutter/material.dart';
import '../../../../core/models/holiday_model.dart';
import '../../../../core/services/holiday_service.dart';
import '../../../../core/widgets/master_calendar/master_calendar.dart';

/// 📅 Feature Widget สำหรับปฏิทินหลัก (MasterCalendar)
/// ทำหน้าที่เป็น Smart Component จัดการ State ของวันที่ และเรียกข้อมูลจาก HolidayService
class MasterCalendar extends StatefulWidget {
  final DateTime? initialDate;
  final ValueChanged<DateTime>? onDateSelected;

  const MasterCalendar({
    super.key,
    this.initialDate,
    this.onDateSelected,
  });

  @override
  State<MasterCalendar> createState() => _MasterCalendarState();
}

class _MasterCalendarState extends State<MasterCalendar> {
  late DateTime _focusedMonth;
  late DateTime _selectedDate;

  List<Holiday> _holidays = [];

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDate ?? DateTime.now();
    _focusedMonth = DateTime(initial.year, initial.month, 1);
    _selectedDate = DateTime(initial.year, initial.month, initial.day);
    _loadHolidays(_focusedMonth.year);
  }

  /// 🌐 ดึงวันหยุดนักขัตฤกษ์ผ่าน HolidayService (Online API + Cache)
  Future<void> _loadHolidays(int year) async {
    try {
      final data = await HolidayService.instance.getHolidays(year);
      if (mounted) {
        setState(() {
          _holidays = data;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _holidays = []; // ไม่แสดงวันหยุดถ้าโหลดไม่ได้ (ไม่ใช้ข้อมูลหลอก)
        });

        // 🔔 แสดงป็อบอัพแจ้งเตือนเมื่อไม่มีเน็ตและไม่มีแคช
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.wifi_off_rounded, color: Color(0xFFFAF6EE), size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'ไม่สามารถโหลดวันหยุดนักขัตฤกษ์ได้ (เนื่องจากไม่มีการเชื่อมต่ออินเทอร์เน็ต)',
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 12,
                      color: Color(0xFFFAF6EE),
                    ),
                  ),
                ),
              ],
            ),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
            backgroundColor: const Color(0xFF3D405B),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  void _handlePreviousMonth() {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1, 1);
    });
    _loadHolidays(_focusedMonth.year);
  }

  void _handleNextMonth() {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 1);
    });
    _loadHolidays(_focusedMonth.year);
  }

  void _handleToday() {
    final now = DateTime.now();
    setState(() {
      _focusedMonth = DateTime(now.year, now.month, 1);
      _selectedDate = DateTime(now.year, now.month, now.day);
    });
    widget.onDateSelected?.call(_selectedDate);
    _loadHolidays(_focusedMonth.year);
  }

  void _handleMonthYearSelected(DateTime newDate) {
    setState(() {
      _focusedMonth = DateTime(newDate.year, newDate.month, 1);
    });
    _loadHolidays(_focusedMonth.year);
  }

  void _handleDateSelected(DateTime date) {
    setState(() {
      _selectedDate = date;
      // ถ้าแตะวันของเดือนอื่น ให้สลับโฟกัสเดือนตามอัตโนมัติ
      if (date.month != _focusedMonth.month || date.year != _focusedMonth.year) {
        _focusedMonth = DateTime(date.year, date.month, 1);
        _loadHolidays(_focusedMonth.year);
      }
    });
    widget.onDateSelected?.call(_selectedDate);
  }

  @override
  Widget build(BuildContext context) {
    return CoreMasterCalendar(
      focusedMonth: _focusedMonth,
      selectedDate: _selectedDate,
      holidays: _holidays,
      onPreviousMonth: _handlePreviousMonth,
      onNextMonth: _handleNextMonth,
      onToday: _handleToday,
      onMonthYearSelected: _handleMonthYearSelected,
      onDateSelected: _handleDateSelected,
    );
  }
}
