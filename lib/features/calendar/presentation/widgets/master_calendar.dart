import 'package:flutter/material.dart';
import '../../../../core/models/holiday_model.dart';
import '../../../../core/services/holiday_service.dart';
import '../../../../core/widgets/master_calendar/master_calendar.dart';
import '../../data/datasources/calendar_mock_datasource.dart';

/// 📅 Feature Widget สำหรับปฏิทินหลัก (MasterCalendar)
/// ทำหน้าที่เป็น Smart Component จัดการ State ของวันที่ และส่งข้อมูลให้ CoreMasterCalendar
class MasterCalendar extends StatefulWidget {
  final DateTime? initialDate;
  final ValueChanged<DateTime>? onDateSelected;
  final ValueChanged<DateTime>? onDateLongPressed;
  final ValueChanged<bool>? onFocusModeChanged;
  final GlobalKey<CalendarDiaryFocusViewState>? focusCanvasKey;
  final ValueChanged<int>? onElementCountChanged;
  final ValueChanged<String?>? onSelectionChanged;
  final ValueChanged<bool>? onDragOverBottomZone;
  final ValueChanged<bool>? onDraggingChanged;

  const MasterCalendar({
    super.key,
    this.initialDate,
    this.onDateSelected,
    this.onDateLongPressed,
    this.onFocusModeChanged,
    this.focusCanvasKey,
    this.onElementCountChanged,
    this.onSelectionChanged,
    this.onDragOverBottomZone,
    this.onDraggingChanged,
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
    final now = widget.initialDate ?? DateTime.now();
    _selectedDate = now;
    _focusedMonth = DateTime(now.year, now.month, 1);
    _loadHolidays(_focusedMonth.year);
  }

  Future<void> _loadHolidays(int year) async {
    try {
      final holidayList = await HolidayService.instance.getHolidays(year);
      if (mounted) {
        setState(() {
          _holidays = holidayList;
        });
      }
    } catch (e) {
      if (mounted) {
        // ใช้ข้อมูลวันหยุดจาก Cache ในเครื่องโดยอัตโนมัติ
        final cached = HolidayService.instance.getHolidayHashMap(year).values.toList();
        setState(() {
          _holidays = cached;
        });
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
      _selectedDate = now;
      _focusedMonth = DateTime(now.year, now.month, 1);
    });
    _loadHolidays(_focusedMonth.year);
    widget.onDateSelected?.call(_selectedDate);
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
      if (date.month != _focusedMonth.month || date.year != _focusedMonth.year) {
        _focusedMonth = DateTime(date.year, date.month, 1);
        _loadHolidays(_focusedMonth.year);
      }
    });
    widget.onDateSelected?.call(_selectedDate);
  }

  void _handleDateLongPressed(DateTime date) {
    widget.onDateLongPressed?.call(date);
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
      onDateLongPressed: _handleDateLongPressed,
      onFocusModeChanged: widget.onFocusModeChanged,
      focusCanvasKey: widget.focusCanvasKey,
      onElementCountChanged: widget.onElementCountChanged,
      onSelectionChanged: widget.onSelectionChanged,
      onDragOverBottomZone: widget.onDragOverBottomZone,
      onDraggingChanged: widget.onDraggingChanged,
      getEventsForDate: CalendarMockDataSource.instance.getEventsForDateSync,
      eventStoreRevision: CalendarMockDataSource.instance.eventStoreRevision,
    );
  }
}
