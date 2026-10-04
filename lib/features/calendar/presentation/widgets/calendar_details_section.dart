import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/models/calendar_shelf_item_model.dart';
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
  final ValueChanged<DateTime>? onDateSelected;

  const CalendarDetailsSection({
    super.key,
    required this.selectedDate,
    this.isExpanded = false,
    this.onToggleExpand,
    this.onExpandChanged,
    this.onAddEvent,
    this.activeCalendarTitles,
    this.onDateSelected,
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

  DateTime get _normalizedSelectedDate => DateTime(
        widget.selectedDate.year,
        widget.selectedDate.month,
        widget.selectedDate.day,
      );

  /// 🪵 กรองรายการกิจกรรมตามปฏิทินที่เปิดอยู่บนหิ้ง (Shelf Filter)
  List<CalendarEvent> _applyShelfFilter(
    List<CalendarEvent> events,
    List<CalendarShelfItem> shelfCalendars,
  ) {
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

    // ดึงรายการ Shelf Calendars เพื่อแมป ID และชื่อปฏิทินที่กำลังเปิดอยู่บนหิ้ง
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
      // 1. ถ้ามี calendarId และตรงกับเล่มที่เปิดอยู่บนหิ้ง
      if (e.calendarId.isNotEmpty && activeCalendarIds.contains(e.calendarId)) {
        return true;
      }

      // 1.1 ตรวจสอบว่า calendarId ตรงกับ calendar เล่มใดบนหิ้งที่กำลัง active
      for (final cal in shelfCalendars) {
        if (cal.id != null && cal.id == e.calendarId) {
          final normCalTitle = normalize(cal.title);
          if (widget.activeCalendarTitles!.contains(cal.title) ||
              normalizedActive.contains(normCalTitle)) {
            return true;
          }
        }
      }

      // 2. ถ้าเทียบกับชื่อปฏิทิน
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

      // 2.1 Fallback กิจกรรมทั่วไป (general / ปฏิทินทั่วไป) ให้แสดงเสมอเมื่อ activeCalendarTitles มีปฏิทินทั่วไป
      if ((e.calendarId == 'general' || e.calendarId.isEmpty || normName == 'ปฏิทินทั่วไป') &&
          normalizedActive.any((a) => a.contains('ปฏิทินทั่วไป') || a.contains('ทั่วไป') || a.isEmpty)) {
        return true;
      }

      // 3. Fallback: ถ้าบนหิ้งมีปฏิทินเล่มเดียว ให้แสดงกิจกรรมเสมอ
      if (shelfCalendars.length <= 1) {
        return true;
      }

      return false;
    }).toList();
  }

  Future<void> _toggleEventCompletion(CalendarEvent event, [bool? targetState]) async {
    final nextState = targetState ?? !event.isCompleted;

    // 1. Data Flow: RAM/UI (0ms) -> SQLite -> Server (Background)
    await ref
        .read(calendarRepositoryProvider)
        .toggleEventCompletion(event, _normalizedSelectedDate, nextState);

    // 2. อัปเดต UI และ Achievements
    ref.read(eventStoreRevisionProvider.notifier).state++;
    ref.invalidate(calendarEventsProvider(_normalizedSelectedDate));
    ref.invalidate(achievementProgressMapProvider);
    if (nextState) {
      ref.read(achievementTriggerServiceProvider).triggerCategoryEvaluation('todo');
      ref.read(achievementTriggerServiceProvider).triggerCategoryEvaluation('streak');
    }
  }

  Future<void> _updateEvent(CalendarEvent updated) async {
    // 1. Data Flow: RAM/UI (0ms) -> SQLite -> Server (Background)
    await ref.read(calendarRepositoryProvider).updateEvent(updated);

    // 2. ถ้าเปลี่ยนเล่มปฏิทิน ให้เปิดเล่มนั้นบนหิ้งอัตโนมัติ เพื่อให้กิจกรรมไม่หายไปจากหน้าจอ
    if (updated.calendarId.isNotEmpty) {
      ref.read(activeShelfCalendarTitlesProvider.notifier).activateCalendar(updated.calendarId);
    }
    if (updated.calendarName.isNotEmpty) {
      ref.read(activeShelfCalendarTitlesProvider.notifier).activateCalendar(updated.calendarName);
    }

    // 3. แจ้งเตือน Riverpod อัปเดต UI ทันที
    ref.read(eventStoreRevisionProvider.notifier).state++;
    ref.invalidate(calendarEventsProvider(_normalizedSelectedDate));
    if (updated.date != _normalizedSelectedDate) {
      ref.invalidate(calendarEventsProvider(
        DateTime(updated.date.year, updated.date.month, updated.date.day),
      ));
    }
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
    ref.invalidate(calendarEventsProvider(_normalizedSelectedDate));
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

    final shelfCalendars = ref.read(shelfCalendarsProvider).valueOrNull ??
        await ref.read(shelfCalendarsProvider.future);

    if (!mounted) return;

    CreateTodoModal.show(
      context,
      initialDate: _normalizedSelectedDate,
      availableCalendars: shelfCalendars,
      initialCalendarTitle: widget.activeCalendarTitles?.firstOrNull,
      sourceRect: sourceRect,
      onCreated: (newEvent) async {
        final normalizedNewDate = DateTime(
          newEvent.date.year,
          newEvent.date.month,
          newEvent.date.day,
        );
        final safeNewEvent = newEvent.copyWith(date: normalizedNewDate);

        await ref.read(calendarRepositoryProvider).addEvent(safeNewEvent);

        // เปิดเล่มปฏิทินของกิจกรรมใหม่บนหิ้งอัตโนมัติ เพื่อให้ Todolist ที่สร้างใหม่ปรากฏทันที
        if (safeNewEvent.calendarId.isNotEmpty) {
          ref.read(activeShelfCalendarTitlesProvider.notifier).activateCalendar(safeNewEvent.calendarId);
        }
        if (safeNewEvent.calendarName.isNotEmpty) {
          ref.read(activeShelfCalendarTitlesProvider.notifier).activateCalendar(safeNewEvent.calendarName);
        }

        ref.read(eventStoreRevisionProvider.notifier).state++;
        ref.invalidate(calendarEventsProvider(_normalizedSelectedDate));
        if (normalizedNewDate != _normalizedSelectedDate) {
          ref.invalidate(calendarEventsProvider(normalizedNewDate));
          widget.onDateSelected?.call(normalizedNewDate);
        }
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

    final eventsAsync = ref.watch(calendarEventsProvider(_normalizedSelectedDate));
    final shelfCalendars = ref.watch(shelfCalendarsProvider).valueOrNull ?? [];
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: colors.woodDark.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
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
                final displayed = _applyShelfFilter(events, shelfCalendars);
                if (displayed.isEmpty) {
                  return CalendarEventEmptyState(onAddEvent: _handleOpenCreateTodo);
                }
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
                      onTapCard: (ctx, evt, [sourceRect]) async {
                        final effectiveCalendars = shelfCalendars.isNotEmpty
                            ? shelfCalendars
                            : (ref.read(shelfCalendarsProvider).valueOrNull ??
                                await ref.read(shelfCalendarsProvider.future));
                        if (!ctx.mounted) return;
                        EventDetailCardModal.show(
                          ctx,
                          event: evt,
                          onToggleComplete: (e) => _toggleEventCompletion(e, e.isCompleted),
                          onUpdateEvent: _updateEvent,
                          onDeleteEvent: (e) => _deleteEvent(e),
                          availableCalendars: effectiveCalendars,
                          sourceRect: sourceRect,
                        );
                      },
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