import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/models/holiday_model.dart';
import '../../../../core/services/holiday_service.dart';
import '../../../../core/widgets/master_calendar/master_calendar.dart';
import '../../../profile/presentation/providers/achievement_providers.dart';
import '../providers/calendar_providers.dart';

/// 📅 Feature Widget สำหรับปฏิทินหลัก (MasterCalendar)
/// ทำหน้าที่เป็น Smart Component จัดการ State ของวันที่ และเชื่อมต่อ Riverpod Architecture
class MasterCalendar extends ConsumerStatefulWidget {
  final DateTime? initialDate;
  final ValueChanged<DateTime>? onDateSelected;
  final ValueChanged<DateTime>? onDateLongPressed;
  final ValueChanged<bool>? onFocusModeChanged;
  final GlobalKey<CalendarDiaryFocusViewState>? focusCanvasKey;
  final ValueChanged<int>? onElementCountChanged;
  final ValueChanged<String?>? onSelectionChanged;
  final ValueChanged<bool>? onDragOverBottomZone;
  final ValueChanged<bool>? onDraggingChanged;
  final Set<String>? activeCalendarTitles;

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
    this.activeCalendarTitles,
  });

  @override
  ConsumerState<MasterCalendar> createState() => _MasterCalendarState();
}

class _MasterCalendarState extends ConsumerState<MasterCalendar> {
  late DateTime _focusedMonth;
  late DateTime _selectedDate;
  List<Holiday> _holidays = [];
  final ValueNotifier<int> _revisionNotifier = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    final now = widget.initialDate ?? DateTime.now();
    _selectedDate = now;
    _focusedMonth = DateTime(now.year, now.month, 1);
    _loadHolidays(_focusedMonth.year);
    // 🚀 โหลด/ซิงค์กิจกรรมทั้งเดือน (Local First 0ms + Background Sync เซิร์ฟเวอร์ครั้งเดียวต่อเดือน)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadEventsForMonth(_focusedMonth);
      }
    });
  }

  void _loadEventsForMonth(DateTime month) {
    ref.read(calendarRepositoryProvider).loadEventsForMonth(month).then((_) {
      if (mounted) {
        ref.read(eventStoreRevisionProvider.notifier).state++;
      }
    });
  }

  @override
  void dispose() {
    _revisionNotifier.dispose();
    super.dispose();
  }

  Future<void> _loadHolidays(int year) async {
    final holidayService = ref.read(holidayServiceProvider);
    try {
      final holidayList = await holidayService.getHolidays(year);
      if (mounted) {
        setState(() {
          _holidays = holidayList;
        });
      }
    } catch (e) {
      if (mounted) {
        // ใช้ข้อมูลวันหยุดจาก Cache ในเครื่องโดยอัตโนมัติ
        final cached = holidayService.getHolidayHashMap(year).values.toList();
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
    _loadEventsForMonth(_focusedMonth);
  }

  void _handleNextMonth() {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 1);
    });
    _loadHolidays(_focusedMonth.year);
    _loadEventsForMonth(_focusedMonth);
  }

  void _handleToday() {
    final now = DateTime.now();
    final prevMonth = _focusedMonth;
    setState(() {
      _selectedDate = now;
      _focusedMonth = DateTime(now.year, now.month, 1);
    });
    _loadHolidays(_focusedMonth.year);
    if (_focusedMonth.year != prevMonth.year || _focusedMonth.month != prevMonth.month) {
      _loadEventsForMonth(_focusedMonth);
    }
    widget.onDateSelected?.call(_selectedDate);
  }

  void _handleMonthYearSelected(DateTime newDate) {
    setState(() {
      _focusedMonth = DateTime(newDate.year, newDate.month, 1);
    });
    _loadHolidays(_focusedMonth.year);
    _loadEventsForMonth(_focusedMonth);
  }

  void _handleDateSelected(DateTime date) {
    setState(() {
      _selectedDate = date;
      if (date.month != _focusedMonth.month || date.year != _focusedMonth.year) {
        _focusedMonth = DateTime(date.year, date.month, 1);
        _loadHolidays(_focusedMonth.year);
        _loadEventsForMonth(_focusedMonth);
      }
    });
    widget.onDateSelected?.call(_selectedDate);
  }

  void _handleDateLongPressed(DateTime date) {
    widget.onDateLongPressed?.call(date);
  }

  @override
  void didUpdateWidget(covariant MasterCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeCalendarTitles != widget.activeCalendarTitles) {
      _revisionNotifier.value++;
    }
  }

  /// 🪵 กรองรายการกิจกรรมบน Month Matrix ตามปฏิทินที่เปิดอยู่บนหิ้ง
  List<CalendarEvent> _applyShelfFilter(List<CalendarEvent> events) {
    if (widget.activeCalendarTitles == null || widget.activeCalendarTitles!.isEmpty) {
      return events;
    }

    String normalize(String s) {
      return s
          .replaceAll(RegExp(r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE00}-\u{FE0F}]', unicode: true), '')
          .replaceAll('🗓️', '')
          .replaceAll('📅', '')
          .replaceAll('📖', '')
          .trim()
          .toLowerCase();
    }

    final normalizedActive = widget.activeCalendarTitles!.map(normalize).toSet();
    final shelfCalendars = ref.read(shelfCalendarsProvider).valueOrNull ?? [];
    final activeCalendarIds = <String>{};
    for (final cal in shelfCalendars) {
      final normCalTitle = normalize(cal.title);
      final isTitleActive = widget.activeCalendarTitles!.contains(cal.title) ||
          normalizedActive.contains(normCalTitle);
      if (isTitleActive && cal.id != null && cal.id!.isNotEmpty) {
        activeCalendarIds.add(cal.id!);
      }
    }

    return events.where((e) {
      if (e.calendarId.isNotEmpty && activeCalendarIds.contains(e.calendarId)) {
        return true;
      }
      final normName = normalize(e.calendarName);
      if (normName.isNotEmpty) {
        if (normalizedActive.contains(normName)) return true;
        for (final active in widget.activeCalendarTitles!) {
          final normActive = normalize(active);
          if (normActive.isNotEmpty &&
              (normName == normActive ||
               normActive.contains(normName) ||
               normName.contains(normActive) ||
               active == e.calendarId ||
               active.contains(e.calendarId))) {
            return true;
          }
        }
      }
      if (shelfCalendars.length <= 1) {
        return true;
      }
      return false;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(calendarRepositoryProvider);
    final revision = ref.watch(eventStoreRevisionProvider);
    final holidayService = ref.watch(holidayServiceProvider);
    final holidayMap = holidayService.getHolidayHashMap(_focusedMonth.year, _holidays);
    ref.watch(shelfCalendarsProvider);
    _revisionNotifier.value = revision;

    List<CalendarEvent> getFilteredEvents(DateTime date) {
      final rawEvents = repo.getEventsForDateSync(date);
      return _applyShelfFilter(rawEvents);
    }

    return CoreMasterCalendar(
      focusedMonth: _focusedMonth,
      selectedDate: _selectedDate,
      holidays: _holidays,
      holidayMap: holidayMap,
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
      onLoadFocusElements: repo.getFocusElements,
      onSaveFocusElements: (date, elements) async {
        await repo.saveFocusElements(date, elements);
        ref.read(achievementTriggerServiceProvider).triggerCategoryEvaluation('focus');
      },
      onDeleteFocusElement: (id) async {
        await repo.deleteFocusElement(id);
        ref.read(achievementTriggerServiceProvider).triggerCategoryEvaluation('focus');
      },
      getEventsForDate: getFilteredEvents,
      eventStoreRevision: _revisionNotifier,
    );
  }
}
