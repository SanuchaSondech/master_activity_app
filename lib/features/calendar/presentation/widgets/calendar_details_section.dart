import 'package:flutter/material.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/models/holiday_model.dart';
import '../../../../core/services/holiday_service.dart';
import '../../../../core/utils/calendar_matrix_helper.dart';
import '../../../../core/widgets/calendar_details/calendar_details.dart';
import '../../data/datasources/calendar_mock_datasource.dart';

/// 📝 คอมโพเนนต์แสดงรายละเอียดกิจกรรมประจำวัน (Daily Event Details Section)
/// ประกอบจากชิ้นส่วนย่อยใน `core/widgets/calendar_details/`
class CalendarDetailsSection extends StatefulWidget {
  final DateTime selectedDate;
  final bool isExpanded;
  final VoidCallback? onToggleExpand;
  final VoidCallback? onAddEvent;

  const CalendarDetailsSection({
    super.key,
    required this.selectedDate,
    this.isExpanded = false,
    this.onToggleExpand,
    this.onAddEvent,
  });

  @override
  State<CalendarDetailsSection> createState() => _CalendarDetailsSectionState();
}

class _CalendarDetailsSectionState extends State<CalendarDetailsSection> {
  List<CalendarEvent> _events = [];
  Holiday? _holiday;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDataForDate(widget.selectedDate);
  }

  @override
  void didUpdateWidget(covariant CalendarDetailsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate.year != widget.selectedDate.year ||
        oldWidget.selectedDate.month != widget.selectedDate.month ||
        oldWidget.selectedDate.day != widget.selectedDate.day) {
      _loadDataForDate(widget.selectedDate);
    }
  }

  Future<void> _loadDataForDate(DateTime date) async {
    setState(() => _isLoading = true);

    final events = await CalendarMockDataSource.instance.getEventsForDate(date);

    Holiday? holiday;
    try {
      final holidayList = await HolidayService.instance.getHolidays(date.year);
      holiday = HolidayService.instance.getHolidayForDate(date, holidayList);
    } catch (_) {
      holiday = null;
    }

    if (mounted) {
      setState(() {
        _events = events;
        _holiday = holiday;
        _isLoading = false;
      });
    }
  }

  void _toggleEventCompletion(int index) {
    setState(() {
      final event = _events[index];
      _events[index] = event.copyWith(isCompleted: !event.isCompleted);
    });
  }

  void _updateEvent(int index, CalendarEvent updated) {
    setState(() {
      _events[index] = updated;
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final bool isToday = (widget.selectedDate.year == now.year &&
        widget.selectedDate.month == now.month &&
        widget.selectedDate.day == now.day);

    final String thaiDayName = CalendarMatrixHelper.thaiWeekdaysShort[widget.selectedDate.weekday % 7];
    final String thaiMonth = CalendarMatrixHelper.thaiMonths[widget.selectedDate.month - 1];
    final int thaiYear = widget.selectedDate.year + 543;
    final String formattedDate = 'วัน$thaiDayNameที่ ${widget.selectedDate.day} $thaiMonth $thaiYear';

    return GestureDetector(
      onTap: () => widget.onToggleExpand?.call(),
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFDF7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE5DDD3), width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14.0),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CalendarDetailsHeader(
              formattedDate: formattedDate,
              isToday: isToday,
              onAddEvent: widget.onAddEvent,
            ),

            const SizedBox(height: 8),
            const Divider(height: 1, color: Color(0xFFF0ECE3)),
            const SizedBox(height: 8),

            if (_holiday != null) ...[
              CalendarHolidayBanner(holiday: _holiday!),
              const SizedBox(height: 8),
            ],

            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE07A5F)),
                      ),
                    )
                  : _events.isEmpty
                      ? const CalendarEventEmptyState()
                      : ListView.separated(
                          padding: EdgeInsets.zero,
                          physics: const BouncingScrollPhysics(),
                          itemCount: _events.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) => CalendarEventCard(
                            event: _events[index],
                            index: index,
                            onToggleCompletion: () => _toggleEventCompletion(index),
                            onUpdateEvent: (updated) => _updateEvent(index, updated),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
