import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/models/holiday_model.dart';
import '../../../../core/services/holiday_service.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../../../../core/utils/calendar_matrix_helper.dart';
import '../../../../core/widgets/calendar_details/calendar_details.dart';
import '../../../../core/widgets/common/cozy_loading_shimmer.dart';
import '../providers/calendar_providers.dart';
import '../../../profile/presentation/providers/achievement_providers.dart';
import 'create_todo_modal.dart';
import 'event_detail_card_modal.dart';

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
  final ValueChanged<bool>? onExpandChanged;
  final VoidCallback? onAddEvent;
  final Set<String>? activeCalendarTitles;

  const CalendarDetailsSection({
    super.key,
    required this.selectedDate,
    this.isExpanded = false,
    this.onToggleExpand,
    this.onExpandChanged,
    this.onAddEvent,
    this.activeCalendarTitles,
  });

  @override
  ConsumerState<CalendarDetailsSection> createState() => _CalendarDetailsSectionState();
}

class _CalendarDetailsSectionState extends ConsumerState<CalendarDetailsSection> {
  Holiday? _holiday;
  double _dragAccumulated = 0.0;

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
    final holidayService = ref.read(holidayServiceProvider);
    Holiday? holiday = holidayService.getHolidayForDate(date);
    try {
      final list = await holidayService.getHolidays(date.year);
      holiday = holidayService.getHolidayForDate(date, list) ?? holiday;
    } catch (_) {}
    if (mounted) setState(() => _holiday = holiday);
  }

  /// 🪵 กรองรายการกิจกรรมตามปฏิทินที่เปิดอยู่บนหิ้ง (Shelf Filter)
  List<CalendarEvent> _applyShelfFilter(List<CalendarEvent> events) {
    if (widget.activeCalendarTitles == null || widget.activeCalendarTitles!.isEmpty) {
      return events;
    }

    String normalize(String s) {
      return s
          .replaceAll('🗓️', '')
          .replaceAll('📅', '')
          .replaceAll('📖', '')
          .trim()
          .toLowerCase();
    }

    final normalizedActive = widget.activeCalendarTitles!.map(normalize).toSet();

    return events.where((e) {
      final normName = normalize(e.calendarName);
      return widget.activeCalendarTitles!.any((active) {
        final normActive = normalize(active);
        return normName == normActive ||
            normActive.contains(normName) ||
            normName.contains(normActive) ||
            active.contains(e.calendarId) ||
            e.calendarId == active;
      }) || normalizedActive.contains(normName);
    }).toList();
  }

  Future<void> _toggleEventCompletion(CalendarEvent event) async {
    final nextState = !event.isCompleted;
    await ref
        .read(calendarRepositoryProvider)
        .toggleEventCompletion(event, widget.selectedDate, nextState);
    ref.read(eventStoreRevisionProvider.notifier).state++;
    ref.invalidate(calendarEventsProvider(widget.selectedDate));
    ref.invalidate(achievementProgressMapProvider);
    if (nextState) {
      ref.read(achievementTriggerServiceProvider).triggerCategoryEvaluation('todo');
      ref.read(achievementTriggerServiceProvider).triggerCategoryEvaluation('streak');
    }
  }

  Future<void> _updateEvent(CalendarEvent updated) async {
    await ref.read(calendarRepositoryProvider).updateEvent(updated);
    ref.read(eventStoreRevisionProvider.notifier).state++;
    ref.invalidate(calendarEventsProvider(widget.selectedDate));
    ref.invalidate(achievementProgressMapProvider);
  }

  Future<void> _deleteEvent(CalendarEvent event) async {
    final isRecurringOrVirtual = event.isRecurring || event.isVirtualOccurrence;

    if (isRecurringOrVirtual && mounted) {
      final colors = context.colors;
      final bool? confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colors.border),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: colors.danger, size: 22),
              const SizedBox(width: 8),
              Text(
                'ลบกิจกรรมทำซ้ำ?',
                style: TextStyle(
                  fontFamily: 'Prompt',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
          content: Text(
            'กิจกรรมนี้เกิดขึ้นซ้ำ การลบจะลบกิจกรรมนี้ทุกรอบรวมถึงประวัติการทำเสร็จทั้งหมด ต้องการดำเนินการต่อหรือไม่?',
            style: TextStyle(
              fontFamily: 'Prompt',
              fontSize: 13,
              color: colors.textSecondary,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                'ยกเลิก',
                style: TextStyle(
                  fontFamily: 'Prompt',
                  color: colors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.danger,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'ลบกิจกรรมทั้งหมด',
                style: TextStyle(
                  fontFamily: 'Prompt',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );

      if (confirm != true) return;
    }

    await ref.read(calendarRepositoryProvider).deleteEvent(event);
    ref.read(eventStoreRevisionProvider.notifier).state++;
    ref.invalidate(calendarEventsProvider(widget.selectedDate));
    ref.invalidate(achievementProgressMapProvider);
    ref.read(achievementTriggerServiceProvider).triggerCategoryEvaluation('todo');
    if (mounted) {
      final colors = context.colors;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'ลบกิจกรรม "${event.title}" เรียบร้อย 🗑️',
            style: const TextStyle(fontFamily: 'Prompt', fontSize: 13),
          ),
          backgroundColor: colors.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }


  Future<void> _handleOpenCreateTodo([Rect? sourceRect]) async {
    if (widget.onAddEvent != null) {
      widget.onAddEvent!();
      return;
    }

    final shelfCalendars = ref.read(shelfCalendarsProvider).valueOrNull;

    CreateTodoModal.show(
      context,
      initialDate: widget.selectedDate,
      availableCalendars: shelfCalendars,
      sourceRect: sourceRect,
      onCreated: (newEvent) async {
        await ref.read(calendarRepositoryProvider).addEvent(newEvent);
        ref.read(eventStoreRevisionProvider.notifier).state++;
        ref.invalidate(calendarEventsProvider(widget.selectedDate));
        ref.invalidate(calendarEventsProvider(newEvent.date));
        ref.invalidate(achievementProgressMapProvider);
        ref.read(achievementTriggerServiceProvider).triggerCategoryEvaluation('todo');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'สร้างกิจกรรม "${newEvent.title}" สำเร็จ',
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
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border, width: 1.5),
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
          // ⎯ ส่วนหัวและแถบดึงขยาย (Interactive Header & Pull Handle)
          // Hitbox ครอบคลุมทั้งส่วนหัวด้านบนของ Todolist เพื่อให้แตะหรือปัด (Swipe Up/Down) ได้ง่าย
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.lightImpact();
              widget.onToggleExpand?.call();
            },
            onVerticalDragStart: (_) => _dragAccumulated = 0.0,
            onVerticalDragUpdate: (details) {
              _dragAccumulated += details.primaryDelta ?? 0.0;
            },
            onVerticalDragEnd: (details) {
              final double velocity = details.primaryVelocity ?? 0.0;
              // ลากขึ้น (Swipe/Drag Up) -> ขยาย
              if (velocity < -120 || _dragAccumulated < -20) {
                HapticFeedback.mediumImpact();
                if (widget.onExpandChanged != null) {
                  widget.onExpandChanged!(true);
                } else if (!widget.isExpanded) {
                  widget.onToggleExpand?.call();
                }
              }
              // ลากลง (Swipe/Drag Down) -> หดกลับ
              else if (velocity > 120 || _dragAccumulated > 20) {
                HapticFeedback.lightImpact();
                if (widget.onExpandChanged != null) {
                  widget.onExpandChanged!(false);
                } else if (widget.isExpanded) {
                  widget.onToggleExpand?.call();
                }
              }
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                    child: Container(
                      width: 38,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: colors.border,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                CalendarDetailsHeader(
                  formattedDate: formattedDate,
                  isToday: isToday,
                  onAddEvent: _handleOpenCreateTodo,
                  onToggleExpand: widget.onToggleExpand,
                  isExpanded: widget.isExpanded,
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),
          Divider(height: 1, color: colors.border),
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
                final shelfCalendars = ref.watch(shelfCalendarsProvider).valueOrNull;
                return ListView.separated(
                  padding: EdgeInsets.zero,
                  physics: const BouncingScrollPhysics(),
                  itemCount: displayed.length,
                  findItemIndexCallback: (Key key) {
                    if (key is ValueKey<String>) {
                      final idx = displayed.indexWhere((e) => e.id == key.value);
                      return idx == -1 ? null : idx;
                    }
                    return null;
                  },
                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final event = displayed[index];
                    return CalendarEventCard(
                      key: ValueKey(event.id),
                      event: event,
                      index: index,
                      onToggleCompletion: () => _toggleEventCompletion(event),
                      onUpdateEvent: _updateEvent,
                      onDeleteEvent: () => _deleteEvent(event),
                      availableCalendars: shelfCalendars,
                      onTapCard: (ctx, evt, [sourceRect]) => EventDetailCardModal.show(
                        ctx,
                        event: evt,
                        onToggleComplete: (e) => _updateEvent(e),
                        onUpdateEvent: _updateEvent,
                        onDeleteEvent: (e) => _deleteEvent(e),
                        availableCalendars: shelfCalendars,
                        sourceRect: sourceRect,
                      ),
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