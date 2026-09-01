import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/models/holiday_model.dart';
import '../../../../core/services/holiday_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/calendar_matrix_helper.dart';
import '../../../../core/widgets/calendar_details/calendar_details.dart';
import '../../../../core/widgets/common/cozy_loading_shimmer.dart';
import '../providers/calendar_providers.dart';
import 'create_todo_modal.dart';

/// 📝 คอมโพเนนต์แสดงรายละเอียดกิจกรรมประจำวัน (Daily Event Details Section)
/// ประกอบจากชิ้นส่วนย่อยใน `core/widgets/calendar_details/` และเชื่อมต่อ Riverpod Architecture
/// รองรับ:
///   - 🪵 การกรองกิจกรรมตามปฏิทินที่เลือกบนหิ้ง (Shelf Filter)
///   - 🗑️ การลบกิจกรรม (Delete Event ผ่าน Repository)
///   - ➕ การสร้างกิจกรรมใหม่ (Create Todo Modal ผ่าน Repository)
class CalendarDetailsSection extends ConsumerStatefulWidget {
  final DateTime selectedDate;
  final bool isExpanded;
  final VoidCallback? onToggleExpand;
  final VoidCallback? onAddEvent;
  final Set<String>? activeCalendarTitles;

  const CalendarDetailsSection({
    super.key,
    required this.selectedDate,
    this.isExpanded = false,
    this.onToggleExpand,
    this.onAddEvent,
    this.activeCalendarTitles,
  });

  @override
  ConsumerState<CalendarDetailsSection> createState() => _CalendarDetailsSectionState();
}

class _CalendarDetailsSectionState extends ConsumerState<CalendarDetailsSection> {
  Holiday? _holiday;

  @override
  void initState() {
    super.initState();
    _loadHoliday(widget.selectedDate);
  }

  @override
  void didUpdateWidget(covariant CalendarDetailsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate.day != widget.selectedDate.day ||
        oldWidget.selectedDate.month != widget.selectedDate.month ||
        oldWidget.selectedDate.year != widget.selectedDate.year) {
      _loadHoliday(widget.selectedDate);
    }
  }

  Future<void> _loadHoliday(DateTime date) async {
    Holiday? holiday = HolidayService.instance.getHolidayForDate(date);
    try {
      final list = await HolidayService.instance.getHolidays(date.year);
      holiday = HolidayService.instance.getHolidayForDate(date, list) ?? holiday;
    } catch (_) {}
    if (mounted) setState(() => _holiday = holiday);
  }

  /// 🪵 กรองรายการกิจกรรมตามปฏิทินที่เปิดอยู่บนหิ้ง (Shelf Filter)
  List<CalendarEvent> _applyShelfFilter(List<CalendarEvent> events) {
    if (widget.activeCalendarTitles == null || widget.activeCalendarTitles!.isEmpty) {
      return events;
    }
    return events.where((e) {
      return widget.activeCalendarTitles!.any((active) =>
          e.calendarName.trim() == active.trim() ||
          active.contains(e.calendarId) ||
          e.calendarName.contains(active));
    }).toList();
  }

  Future<void> _toggleEventCompletion(CalendarEvent event) async {
    await ref
        .read(calendarRepositoryProvider)
        .updateEvent(event.copyWith(isCompleted: !event.isCompleted));
    ref.read(eventStoreRevisionProvider.notifier).state++;
  }

  Future<void> _updateEvent(CalendarEvent updated) async {
    await ref.read(calendarRepositoryProvider).updateEvent(updated);
    ref.read(eventStoreRevisionProvider.notifier).state++;
  }

  Future<void> _deleteEvent(CalendarEvent event) async {
    await ref.read(calendarRepositoryProvider).deleteEvent(event);
    ref.read(eventStoreRevisionProvider.notifier).state++;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'ลบกิจกรรม "${event.title}" เรียบร้อย 🗑️',
            style: const TextStyle(fontFamily: 'Prompt', fontSize: 13),
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _handleOpenCreateTodo() async {
    if (widget.onAddEvent != null) {
      widget.onAddEvent!();
      return;
    }

    CreateTodoModal.show(
      context,
      initialDate: widget.selectedDate,
      onCreated: (newEvent) async {
        await ref.read(calendarRepositoryProvider).addEvent(newEvent);
        ref.read(eventStoreRevisionProvider.notifier).state++;

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'สร้างกิจกรรม "${newEvent.title}" สำเร็จ ✨',
                style: const TextStyle(fontFamily: 'Prompt', fontSize: 13),
              ),
              backgroundColor: newEvent.color,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
    );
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

    final eventsAsync = ref.watch(calendarEventsProvider(widget.selectedDate));

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.only(left: 14.0, right: 14.0, top: 8.0, bottom: 14.0),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ⎯ แถบดึงขยาย (Pull Handle) สำหรับขยายการ์ดอย่างตั้งใจ
          Center(
            child: GestureDetector(
              onTap: () => widget.onToggleExpand?.call(),
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),

          CalendarDetailsHeader(
            formattedDate: formattedDate,
            isToday: isToday,
            onAddEvent: _handleOpenCreateTodo,
            onToggleExpand: widget.onToggleExpand,
            isExpanded: widget.isExpanded,
          ),

          const SizedBox(height: 8),
          const Divider(height: 1, color: Color(0xFFF0ECE3)),
          const SizedBox(height: 8),

          if (_holiday != null) ...[
            CalendarHolidayBanner(holiday: _holiday!),
            const SizedBox(height: 8),
          ],

          Expanded(
            child: eventsAsync.when(
              loading: () => const SingleChildScrollView(
                physics: NeverScrollableScrollPhysics(),
                child: CozyEventListSkeleton(count: 3),
              ),
              error: (err, stack) => CalendarEventEmptyState(onAddEvent: _handleOpenCreateTodo),
              data: (events) {
                final displayed = _applyShelfFilter(events);
                if (displayed.isEmpty) {
                  return CalendarEventEmptyState(onAddEvent: _handleOpenCreateTodo);
                }
                return ListView.separated(
                  padding: EdgeInsets.zero,
                  physics: const BouncingScrollPhysics(),
                  itemCount: displayed.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final event = displayed[index];
                    return CalendarEventCard(
                      event: event,
                      index: index,
                      onToggleCompletion: () => _toggleEventCompletion(event),
                      onUpdateEvent: _updateEvent,
                      onDeleteEvent: () => _deleteEvent(event),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
