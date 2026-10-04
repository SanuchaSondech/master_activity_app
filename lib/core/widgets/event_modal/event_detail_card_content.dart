import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../../models/calendar_event_model.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../../models/calendar_shelf_item_model.dart';
import 'cozy_modal_scaffold.dart';
import 'event_detail_display.dart';
import 'event_edit_form.dart';

/// 🗂️ การ์ดรายละเอียดกิจกรรมสำเร็จรูป (Shell Orchestrator)
/// ทำหน้าที่สลับแสดงผลระหว่าง [EventDetailDisplay] (View Mode)
/// และ [EventEditForm] (Edit Mode) ตามข้อกำหนด Phase 2 Task 2.1.3
class EventDetailCardContent extends StatefulWidget {
  final CalendarEvent event;
  final ValueChanged<CalendarEvent> onToggleComplete;
  final ValueChanged<CalendarEvent>? onUpdateEvent;
  final ValueChanged<CalendarEvent>? onDeleteEvent;
  final List<CalendarShelfItem>? availableCalendars;
  final bool initialIsEditing;
  final VoidCallback? onSwitchToEdit;

  const EventDetailCardContent({
    super.key,
    required this.event,
    required this.onToggleComplete,
    this.onUpdateEvent,
    this.onDeleteEvent,
    this.availableCalendars,
    this.initialIsEditing = false,
    this.onSwitchToEdit,
  });

  @override
  State<EventDetailCardContent> createState() => _EventDetailCardContentState();
}

class _EventDetailCardContentState extends State<EventDetailCardContent> {
  late CalendarEvent _currentEvent;
  late bool _isEditing;
  late List<Map<String, dynamic>> _calendarBooks;
  late int _selectedBookIndex;

  @override
  void initState() {
    super.initState();
    _currentEvent = widget.event;
    _isEditing = widget.initialIsEditing;
    _setupCalendarBooks();
  }

  @override
  void didUpdateWidget(EventDetailCardContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.event != oldWidget.event ||
        widget.availableCalendars != oldWidget.availableCalendars) {
      _currentEvent = widget.event;
      _setupCalendarBooks();
    }
  }

  void _setupCalendarBooks() {
    if (widget.availableCalendars != null && widget.availableCalendars!.isNotEmpty) {
      _calendarBooks = widget.availableCalendars!.map((cal) {
        final cleanTitle = cal.title
            .replaceAll('🗓️', '')
            .replaceAll('📅', '')
            .replaceAll('📖', '')
            .trim();
        return {
          'id': (cal.id != null && cal.id!.isNotEmpty) ? cal.id! : const Uuid().v4(),
          'title': cleanTitle.isNotEmpty ? cleanTitle : 'ปฏิทินทั่วไป',
          'fullTitle': cal.title,
          'color': cal.headerColor ?? const Color(0xFFE07A5F),
          'defaultIcon': null,
        };
      }).toList();
    } else {
      final cleanName = _currentEvent.calendarName
          .replaceAll('🗓️', '')
          .replaceAll('📅', '')
          .replaceAll('📖', '')
          .trim();
      _calendarBooks = [
        {
          'id': _currentEvent.calendarId,
          'title': cleanName.isNotEmpty ? cleanName : 'ปฏิทินทั่วไป',
          'fullTitle': _currentEvent.calendarName,
          'color': _currentEvent.color,
          'defaultIcon': null,
        },
      ];
    }

    final cleanName = _currentEvent.calendarName
        .replaceAll('🗓️', '')
        .replaceAll('📅', '')
        .replaceAll('📖', '')
        .trim();

    int foundIndex = -1;
    if (_currentEvent.calendarId.isNotEmpty) {
      foundIndex = _calendarBooks.indexWhere((b) => b['id'] == _currentEvent.calendarId);
    }
    if (foundIndex == -1 && cleanName.isNotEmpty) {
      foundIndex = _calendarBooks.indexWhere((b) => b['title'] == cleanName);
    }

    if (foundIndex != -1) {
      _selectedBookIndex = foundIndex;
    } else {
      _calendarBooks.insert(0, {
        'id': _currentEvent.calendarId.isNotEmpty ? _currentEvent.calendarId : const Uuid().v4(),
        'title': cleanName.isNotEmpty ? cleanName : 'ปฏิทินปัจจุบัน',
        'fullTitle': _currentEvent.calendarName,
        'color': _currentEvent.color,
        'defaultIcon': null,
      });
      _selectedBookIndex = 0;
    }
  }

  void _handleToggleStatus() {
    HapticFeedback.mediumImpact();
    final newStatus = !_currentEvent.isCompleted;
    final updated = _currentEvent.copyWith(isCompleted: newStatus);

    setState(() {
      _currentEvent = updated;
    });

    widget.onToggleComplete(updated);

    final messenger = ScaffoldMessenger.of(context);
    final colors = context.colors;
    Navigator.of(context).pop();

    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              newStatus ? Icons.check_circle_rounded : Icons.pending_actions_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              newStatus ? 'เปลี่ยนสถานะเป็นเรียบร้อยแล้ว' : 'เปลี่ยนสถานะเป็นรอดำเนินการ',
              style: const TextStyle(fontFamily: 'Prompt'),
            ),
          ],
        ),
        backgroundColor: newStatus ? colors.buttonPrimary : colors.textPrimary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleSave(CalendarEvent updated) {
    setState(() {
      _currentEvent = updated;
    });
    widget.onUpdateEvent?.call(updated);
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  void _handleCancel() {
    if (widget.initialIsEditing) {
      Navigator.pop(context);
    } else {
      setState(() {
        _isEditing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return CozyModalScaffold(
      maxWidth: 390,
      padding: const EdgeInsets.fromLTRB(16.0, 14.0, 16.0, 16.0),
      child: _isEditing
          ? EventEditForm(
              event: _currentEvent,
              calendarBooks: _calendarBooks,
              initialBookIndex: _selectedBookIndex,
              onSave: _handleSave,
              onCancel: _handleCancel,
              onDeleteEvent: widget.onDeleteEvent,
            )
          : EventDetailDisplay(
              event: _currentEvent,
              onEditPressed: widget.onSwitchToEdit ?? () => setState(() => _isEditing = true),
              onToggleComplete: _handleToggleStatus,
              onClose: () => Navigator.pop(context),
            ),
    );
  }
}