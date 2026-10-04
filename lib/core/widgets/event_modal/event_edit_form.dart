import 'package:flutter/material.dart';
import '../../models/calendar_event_model.dart';
import '../../models/event_recurrence_rule.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../common/cozy_shake_widget.dart';
import 'calendar_book_selector.dart';
import 'cozy_color_palette_picker.dart';
import 'cozy_date_time_bar.dart';
import 'cozy_icon_picker.dart';
import 'cozy_optional_chip.dart';
import 'cozy_tag_selector.dart';

/// 📝 โหมดแก้ไขกิจกรรม (Edit Mode Component)
/// สกัดออกมาจาก EventDetailCardContent ตาม Phase 2 Task 2.1.2
class EventEditForm extends StatefulWidget {
  final CalendarEvent event;
  final List<Map<String, dynamic>> calendarBooks;
  final int initialBookIndex;
  final ValueChanged<CalendarEvent> onSave;
  final VoidCallback onCancel;
  final ValueChanged<CalendarEvent>? onDeleteEvent;

  const EventEditForm({
    super.key,
    required this.event,
    required this.calendarBooks,
    required this.initialBookIndex,
    required this.onSave,
    required this.onCancel,
    this.onDeleteEvent,
  });

  @override
  State<EventEditForm> createState() => _EventEditFormState();
}

class _EventEditFormState extends State<EventEditForm> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late Color _selectedColor;
  String? _selectedIcon;
  String? _selectedCategory;
  late DateTime _eventDate;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late bool _isAllDay;
  late int _selectedBookIndex;
  late EventRecurrenceRule _recurrenceRule;

  bool _showTagPicker = false;
  bool _showIconPicker = false;
  bool _showColorPicker = false;

  String? _errorMessage;
  final GlobalKey<CozyShakeWidgetState> _shakeKey = GlobalKey<CozyShakeWidgetState>();

  @override
  void initState() {
    super.initState();
    _initFields();
  }

  void _initFields() {
    _titleController = TextEditingController(text: widget.event.title);
    _descriptionController = TextEditingController(text: widget.event.description ?? '');
    _selectedColor = widget.event.color;
    final rawIcon = widget.event.icon;
    _selectedIcon = (rawIcon == '🗓️' || rawIcon == '📅') ? null : rawIcon;
    _selectedCategory = widget.event.category;
    _eventDate = widget.event.date;
    _isAllDay = widget.event.isAllDay;
    _selectedBookIndex = widget.initialBookIndex;
    _recurrenceRule = widget.event.recurrenceRule ?? EventRecurrenceRule.none();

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

  void _onBookSelected(int index) {
    _clearError();
    setState(() {
      _selectedBookIndex = index;
      final book = widget.calendarBooks[index];
      _selectedColor = book['color'] as Color;
      if (_selectedIcon == null || _selectedIcon == '🗓️' || _selectedIcon == '📅') {
        _selectedIcon = book['defaultIcon'] as String?;
      }
    });
  }

  @override
  void dispose() {
    _titleController.removeListener(_clearError);
    _descriptionController.removeListener(_clearError);
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      _shakeKey.currentState?.shake();
      setState(() {
        _errorMessage = 'กรุณาระบุชื่อกิจกรรมก่อนบันทึก';
      });
      return;
    }

    final book = (widget.calendarBooks.isNotEmpty &&
            _selectedBookIndex >= 0 &&
            _selectedBookIndex < widget.calendarBooks.length)
        ? widget.calendarBooks[_selectedBookIndex]
        : null;

    final String? calName = book != null
        ? ((book['fullTitle'] as String?)?.isNotEmpty == true
            ? book['fullTitle'] as String
            : book['title'] as String)
        : null;

    final updated = widget.event.copyWith(
      title: title,
      description: _descriptionController.text.trim(),
      calendarId: book != null ? book['id'] as String : widget.event.calendarId,
      calendarName: calName ?? widget.event.calendarName,
      color: _selectedColor,
      icon: _selectedIcon,
      category: _selectedCategory,
      date: _eventDate,
      startTime: _isAllDay
          ? null
          : '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}',
      endTime: _isAllDay
          ? null
          : '${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}',
      isAllDay: _isAllDay,
      recurrenceRule: _recurrenceRule.isRecurring ? _recurrenceRule : null,
    );

    widget.onSave(updated);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final mediaQuery = MediaQuery.of(context);
    final availableHeight = mediaQuery.size.height - mediaQuery.viewInsets.bottom;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: (availableHeight - 64).clamp(240.0, availableHeight),
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷️ 1. หัวข้อและปุ่มลบ
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: _selectedColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: (_selectedIcon != null &&
                                _selectedIcon!.isNotEmpty &&
                                _selectedIcon != '🗓️' &&
                                _selectedIcon != '📅')
                            ? Text(_selectedIcon!, style: const TextStyle(fontSize: 15))
                            : Icon(Icons.edit_calendar_rounded, size: 16, color: _selectedColor),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'แก้ไขกิจกรรม',
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                if (widget.onDeleteEvent != null)
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onDeleteEvent!(widget.event);
                    },
                    icon: Icon(Icons.delete_outline_rounded, size: 21, color: colors.danger),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),

            const SizedBox(height: 10),

            // 📝 2. ช่องใส่ชื่อกิจกรรม
            TextField(
          controller: _titleController,
          autofocus: true,
          style: TextStyle(
            fontFamily: 'Prompt',
            fontSize: 14,
            color: colors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
          decoration: InputDecoration(
            hintText: 'ชื่อกิจกรรมหรือสิ่งที่ต้องทำ... *',
            hintStyle: TextStyle(fontFamily: 'Prompt', fontSize: 13, color: colors.textHint),
            filled: true,
            fillColor: colors.surface,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: colors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: colors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: _selectedColor, width: 1.8),
            ),
          ),
        ),

        const SizedBox(height: 10),

        // 🪵 3. เลือกหมวดหมู่ปฏิทิน (สกัดเป็น CalendarBookSelector)
        CalendarBookSelector(
          books: widget.calendarBooks,
          selectedIndex: _selectedBookIndex,
          onBookSelected: _onBookSelected,
        ),

        const SizedBox(height: 10),

        // ⏰ 4. แผงวันที่และเวลา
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
          recurrenceRule: _recurrenceRule,
          onRecurrenceRuleChanged: (r) {
            _clearError();
            setState(() => _recurrenceRule = r);
          },
        ),

        const SizedBox(height: 10),

        // ⚪ 5. ทางเลือกเพิ่มเติม (Optional Action Chips) - ใช้ Vector Icon สะอาดตาไม่ซ้ำซ้อน
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            CozyOptionalChip(
              icon: Icons.tag_rounded,
              label: _selectedCategory != null && _selectedCategory!.isNotEmpty
                  ? '#$_selectedCategory'
                  : 'หมวดหมู่ย่อย',
              isActive: _showTagPicker || (_selectedCategory != null && _selectedCategory!.isNotEmpty),
              primaryColor: _selectedColor,
              onTap: () {
                _clearError();
                setState(() => _showTagPicker = !_showTagPicker);
              },
            ),
            CozyOptionalChip(
              icon: Icons.insert_emoticon_rounded,
              label: (_selectedIcon != null &&
                      _selectedIcon!.isNotEmpty &&
                      _selectedIcon != '🗓️' &&
                      _selectedIcon != '📅')
                  ? _selectedIcon!
                  : 'ไอคอน',
              isActive: _showIconPicker ||
                  (_selectedIcon != null &&
                      _selectedIcon!.isNotEmpty &&
                      _selectedIcon != '🗓️' &&
                      _selectedIcon != '📅'),
              primaryColor: _selectedColor,
              onTap: () {
                _clearError();
                setState(() => _showIconPicker = !_showIconPicker);
              },
            ),
            CozyOptionalChip(
              icon: Icons.palette_outlined,
              label: 'สี',
              isActive: _showColorPicker,
              primaryColor: _selectedColor,
              onTap: () {
                _clearError();
                setState(() => _showColorPicker = !_showColorPicker);
              },
            ),
          ],
        ),

        if (_showTagPicker) ...[
          const SizedBox(height: 8),
          CozyTagSelector(
            selectedCategory: _selectedCategory,
            onCategorySelected: (cat) {
              _clearError();
              setState(() => _selectedCategory = cat);
            },
            primaryColor: _selectedColor,
          ),
        ],

        if (_showIconPicker) ...[
          const SizedBox(height: 8),
          CozyIconPicker(
            selectedIcon: _selectedIcon,
            onIconSelected: (ic) {
              _clearError();
              setState(() => _selectedIcon = ic);
            },
            primaryColor: _selectedColor,
          ),
        ],

        if (_showColorPicker) ...[
          const SizedBox(height: 8),
          CozyColorPalettePicker(
            selectedColor: _selectedColor,
            onColorSelected: (c) {
              _clearError();
              setState(() => _selectedColor = c);
            },
          ),
        ],

        const SizedBox(height: 10),

        // 📝 6. รายละเอียด/โน้ตเพิ่มเติม
        TextField(
          controller: _descriptionController,
          maxLines: 2,
          style: TextStyle(fontFamily: 'Prompt', fontSize: 12, color: colors.textPrimary),
          decoration: InputDecoration(
            hintText: 'รายละเอียดหรือโน้ตเพิ่มเติม (ถ้ามี)...',
            hintStyle: TextStyle(fontFamily: 'Prompt', fontSize: 11.5, color: colors.textHint),
            filled: true,
            fillColor: colors.surface,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: colors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: colors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: _selectedColor, width: 1.5),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // 🔘 7. ปุ่มยกเลิก และปุ่มบันทึก (ตาม Flow บนลงล่าง ไม่ล็อกที่ขอบล่าง) พร้อมสูตรโค้งนอกโค้งใน R_inner = 8
        CozyShakeWidget(
          key: _shakeKey,
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton(
                    onPressed: widget.onCancel,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: colors.border),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      backgroundColor: colors.surface,
                    ),
                    child: Text(
                      'ยกเลิก',
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    onPressed: _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text(
                      'บันทึกกิจกรรม',
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        if (_errorMessage != null) ...[
          const SizedBox(height: 6),
          Center(
            child: AnimatedOpacity(
              opacity: _errorMessage != null ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: Text(
                '* $_errorMessage',
                style: TextStyle(
                  fontFamily: 'Prompt',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: colors.danger,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
        const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}