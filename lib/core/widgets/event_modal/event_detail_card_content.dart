import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../../models/calendar_event_model.dart';
import '../../theme/base/app_theme_colors_extension.dart';
import '../mini_calendar_on_shelf/calendar_shelf.dart';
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

  const EventDetailCardContent({
    super.key,
    required this.event,
    required this.onToggleComplete,
    this.onUpdateEvent,
    this.onDeleteEvent,
    this.availableCalendars,
    this.initialIsEditing = false,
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

  void _setupCalendarBooks() {
    if (widget.availableCalendars != null && widget.availableCalendars!.isNotEmpty) {
      _calendarBooks = widget.availableCalendars!.map((cal) {
        return {
          'id': cal.id ?? const Uuid().v4(),
          'title': cal.title,
          'color': cal.headerColor ?? const Color(0xFFE07A5F),
          'defaultIcon': '🗓️',
        };
      }).toList();
    } else {
      _calendarBooks = [
        {
          'id': _currentEvent.calendarId,
          'title': _currentEvent.calendarName.isNotEmpty
              ? _currentEvent.calendarName
              : 'ปฏิทินทั่วไป 🗓️',
          'color': _currentEvent.color,
          'defaultIcon': '🗓️',
        },
      ];
    }

    final foundIndex = _calendarBooks.indexWhere((b) => b['id'] == _currentEvent.calendarId);
    if (foundIndex != -1) {
      _selectedBookIndex = foundIndex;
    } else {
      _calendarBooks.insert(0, {
        'id': _currentEvent.calendarId,
        'title': _currentEvent.calendarName.isNotEmpty
            ? _currentEvent.calendarName
            : 'ปฏิทินปัจจุบัน',
        'color': _currentEvent.color,
        'defaultIcon': '🗓️',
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
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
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
              onEditPressed: () => setState(() => _isEditing = true),
              onToggleComplete: _handleToggleStatus,
              onClose: () => Navigator.pop(context),
            ),
    );
  }
}
