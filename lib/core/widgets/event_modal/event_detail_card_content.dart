import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/calendar_event_model.dart';
import '../../utils/calendar_matrix_helper.dart';
import '../common/cozy_shake_widget.dart';
import 'cozy_color_palette_picker.dart';
import 'cozy_date_time_bar.dart';
import 'cozy_icon_picker.dart';
import 'cozy_modal_scaffold.dart';
import 'cozy_tag_selector.dart';

/// 🗂️ การ์ดรายละเอียดกิจกรรมสำเร็จรูป (Core Reusable Detail Card Content)
class EventDetailCardContent extends StatefulWidget {
  final CalendarEvent event;
  final ValueChanged<CalendarEvent> onToggleComplete;
  final ValueChanged<CalendarEvent>? onUpdateEvent;
  final ValueChanged<CalendarEvent>? onDeleteEvent;

  const EventDetailCardContent({
    super.key,
    required this.event,
    required this.onToggleComplete,
    this.onUpdateEvent,
    this.onDeleteEvent,
  });

  @override
  State<EventDetailCardContent> createState() => _EventDetailCardContentState();
}

class _EventDetailCardContentState extends State<EventDetailCardContent> {
  late bool _isCompleted;
  bool _isEditing = false;

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late Color _selectedColor;
  String? _selectedIcon;
  String? _selectedCategory;
  late DateTime _eventDate;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late bool _isAllDay;

  // ⚠️ ข้อความแจ้งเตือนข้อผิดพลาดใต้ปุ่ม และกุญแจสั่นปุ่ม (Inline Error & Shake)
  String? _errorMessage;
  final GlobalKey<CozyShakeWidgetState> _shakeKey = GlobalKey<CozyShakeWidgetState>();

  @override
  void initState() {
    super.initState();
    _isCompleted = widget.event.isCompleted;
    _initEditingFields();
  }

  void _initEditingFields() {
    _titleController = TextEditingController(text: widget.event.title);
    _descriptionController = TextEditingController(text: widget.event.description ?? '');
    _selectedColor = widget.event.color;
    _selectedIcon = widget.event.icon;
    _selectedCategory = widget.event.category;
    _eventDate = widget.event.date;
    _isAllDay = widget.event.isAllDay;

    _startTime = widget.event.startTime != null
        ? _parseTime(widget.event.startTime!)
        : const TimeOfDay(hour: 9, minute: 0);

    _endTime = widget.event.endTime != null
        ? _parseTime(widget.event.endTime!)
        : const TimeOfDay(hour: 10, minute: 0);

    _titleController.addListener(_clearError);
    _descriptionController.addListener(_clearError);
  }

  TimeOfDay _parseTime(String timeStr) {
    try {
      final parts = timeStr.split(':');
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    } catch (_) {
      return const TimeOfDay(hour: 9, minute: 0);
    }
  }

  void _clearError() {
    if (_errorMessage != null) {
      setState(() => _errorMessage = null);
    }
  }

  @override
  void dispose() {
    _titleController.removeListener(_clearError);
    _descriptionController.removeListener(_clearError);
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _toggleStatus() {
    HapticFeedback.mediumImpact();
    setState(() {
      _isCompleted = !_isCompleted;
    });

    final updated = widget.event.copyWith(isCompleted: _isCompleted);
    widget.onToggleComplete(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              _isCompleted ? Icons.check_circle_rounded : Icons.pending_actions_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              _isCompleted ? 'เปลี่ยนสถานะเป็น Done แล้ว! 🐾🎉' : 'เปลี่ยนสถานะเป็น Pending ⏳',
              style: const TextStyle(fontFamily: 'Prompt'),
            ),
          ],
        ),
        backgroundColor: _isCompleted ? const Color(0xFF81B29A) : const Color(0xFF3D405B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _saveEdits() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      _shakeKey.currentState?.shake();
      setState(() {
        _errorMessage = 'กรุณาระบุชื่อกิจกรรมก่อนบันทึก';
      });
      return;
    }

    final updated = widget.event.copyWith(
      title: title,
      description: _descriptionController.text.trim(),
      color: _selectedColor,
      icon: _selectedIcon,
      category: _selectedCategory,
      date: _eventDate,
      startTime: _isAllDay ? null : '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}',
      endTime: _isAllDay ? null : '${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}',
      isAllDay: _isAllDay,
      isCompleted: _isCompleted,
    );

    widget.onUpdateEvent?.call(updated);
    HapticFeedback.mediumImpact();
    setState(() => _isEditing = false);
  }

  @override
  Widget build(BuildContext context) {
    final String dateStr = CalendarMatrixHelper.formatThaiShortDate(_eventDate);

    return CozyModalScaffold(
      maxWidth: 390,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🏷️ 1. หัวข้อกิจกรรม + ปุ่มปิด [X]
          if (_isEditing) ...[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _titleController,
                    autofocus: true,
                    style: const TextStyle(fontFamily: 'Prompt', fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF3D405B)),
                    decoration: InputDecoration(
                      hintText: 'ชื่อกิจกรรม...',
                      filled: true,
                      fillColor: const Color(0xFFFAF6EE),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: _selectedColor, width: 1.5)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 22, color: Color(0xFF8D99AE)),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ] else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '${_selectedIcon != null && _selectedIcon!.isNotEmpty ? '$_selectedIcon ' : ''}${_titleController.text}',
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: _isCompleted ? const Color(0xFF8D99AE) : const Color(0xFF3D405B),
                      decoration: _isCompleted ? TextDecoration.lineThrough : null,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 22, color: Color(0xFF8D99AE)),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ],

          const SizedBox(height: 8),

          // 🏷️ 2. หมวดหมู่, แท็ก & สี
          if (_isEditing) ...[
            const Text('📁 แท็กหมวดหมู่ย่อย', style: TextStyle(fontFamily: 'Prompt', fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF3D405B))),
            const SizedBox(height: 5),
            CozyTagSelector(
              selectedCategory: _selectedCategory,
              onCategorySelected: (cat) {
                _clearError();
                setState(() => _selectedCategory = cat);
              },
              primaryColor: _selectedColor,
            ),
            const SizedBox(height: 8),
            const Text('✨ ไอคอนสัญลักษณ์', style: TextStyle(fontFamily: 'Prompt', fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF3D405B))),
            const SizedBox(height: 5),
            CozyIconPicker(
              selectedIcon: _selectedIcon,
              onIconSelected: (ic) {
                _clearError();
                setState(() => _selectedIcon = ic);
              },
              primaryColor: _selectedColor,
            ),
            const SizedBox(height: 8),
            const Text('🎨 สีประจำกิจกรรม', style: TextStyle(fontFamily: 'Prompt', fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF3D405B))),
            const SizedBox(height: 5),
            CozyColorPalettePicker(
              selectedColor: _selectedColor,
              onColorSelected: (c) {
                _clearError();
                setState(() => _selectedColor = c);
              },
            ),
          ] else ...[
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _selectedColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: _selectedColor.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 7, height: 7, decoration: BoxDecoration(color: _selectedColor, shape: BoxShape.circle)),
                      const SizedBox(width: 5),
                      Text(
                        widget.event.calendarName,
                        style: TextStyle(fontFamily: 'Prompt', fontSize: 11, fontWeight: FontWeight.bold, color: _selectedColor),
                      ),
                    ],
                  ),
                ),
                if (widget.event.category != null && widget.event.category!.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF6EE),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE5DDD3)),
                    ),
                    child: Text(
                      '#${widget.event.category}',
                      style: const TextStyle(fontFamily: 'Prompt', fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF8D99AE)),
                    ),
                  ),
              ],
            ),
          ],

          const SizedBox(height: 10),

          // 📅 3. แผงวันที่ & เวลา
          if (_isEditing) ...[
            CozyDateTimeBar(
              date: _eventDate,
              onDateChanged: (d) {
                _clearError();
                setState(() => _eventDate = d);
              },
              isAllDay: _isAllDay,
              onAllDayChanged: (val) {
                _clearError();
                setState(() => _isAllDay = val);
              },
              startTime: _startTime,
              onStartTimeChanged: (t) {
                _clearError();
                setState(() => _startTime = t);
              },
              endTime: _endTime,
              onEndTimeChanged: (t) {
                _clearError();
                setState(() => _endTime = t);
              },
              primaryColor: _selectedColor,
            ),
          ] else ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF6EE),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE5DDD3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_rounded, size: 14, color: _selectedColor),
                  const SizedBox(width: 6),
                  Text(dateStr, style: const TextStyle(fontFamily: 'Prompt', fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF3D405B))),
                  const Spacer(),
                  Icon(Icons.access_time_rounded, size: 14, color: _selectedColor),
                  const SizedBox(width: 4),
                  Text(
                    _isAllDay
                        ? 'ตลอดวัน'
                        : '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')} - ${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(fontFamily: 'Prompt', fontSize: 11.5, color: Color(0xFF3D405B), fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 10),

          // 📝 4. รายละเอียด / โน้ต
          if (_isEditing) ...[
            TextField(
              controller: _descriptionController,
              maxLines: 2,
              style: const TextStyle(fontFamily: 'Prompt', fontSize: 12, color: Color(0xFF3D405B)),
              decoration: InputDecoration(
                hintText: '📝 รายละเอียดหรือโน้ตเพิ่มเติม...',
                filled: true,
                fillColor: const Color(0xFFFAF6EE),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: _selectedColor, width: 1.5)),
              ),
            ),
          ] else if (widget.event.description != null && widget.event.description!.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF6EE),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5DDD3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.notes_rounded, size: 14, color: Color(0xFF8D99AE)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.event.description!,
                      style: const TextStyle(fontFamily: 'Prompt', fontSize: 11.5, color: Color(0xFF3D405B), height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          // 🔘 5. ปุ่ม Actions พร้อมอนิเมชั่นสั่นเมื่อ Error (CozyShakeWidget)
          if (_isEditing) ...[
            CozyShakeWidget(
              key: _shakeKey,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _initEditingFields();
                        _clearError();
                        setState(() => _isEditing = false);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        side: const BorderSide(color: Color(0xFFE5DDD3)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('ยกเลิก', style: TextStyle(fontFamily: 'Prompt', fontSize: 12.5, color: Color(0xFF8D99AE))),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveEdits,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _selectedColor,
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('บันทึก', style: TextStyle(fontFamily: 'Prompt', fontSize: 12.5, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
            // ⚠️ ข้อความแจ้งเตือน Error ใต้ปุ่ม (Inline Error Message)
            if (_errorMessage != null) ...[
              const SizedBox(height: 6),
              Center(
                child: AnimatedOpacity(
                  opacity: _errorMessage != null ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    '* $_errorMessage',
                    style: const TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFD64545),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _clearError();
                      setState(() => _isEditing = true);
                    },
                    icon: const Icon(Icons.edit_outlined, size: 15, color: Color(0xFF3D405B)),
                    label: const Text('แก้ไข', style: TextStyle(fontFamily: 'Prompt', fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF3D405B))),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      backgroundColor: const Color(0xFFFAF6EE),
                      side: const BorderSide(color: Color(0xFFE5DDD3)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // 🔘 ปุ่ม Done / Undo
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _toggleStatus,
                    icon: Icon(
                      _isCompleted ? Icons.undo_rounded : Icons.check_circle_outline_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    label: Text(
                      _isCompleted ? 'Undo' : 'Done',
                      style: const TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isCompleted ? const Color(0xFF8D99AE) : const Color(0xFF81B29A),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
