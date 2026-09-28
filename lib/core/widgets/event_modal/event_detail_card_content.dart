import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../../models/calendar_event_model.dart';
import '../../utils/calendar_matrix_helper.dart';
import '../common/cozy_shake_widget.dart';
import '../mini_calendar_on_shelf/calendar_shelf.dart';
import 'cozy_color_palette_picker.dart';
import 'cozy_date_time_bar.dart';
import 'cozy_icon_picker.dart';
import 'cozy_modal_scaffold.dart';
import 'cozy_tag_selector.dart';

/// 🗂️ การ์ดรายละเอียดกิจกรรมสำเร็จรูป (Core Reusable Detail Card Content)
/// รองรับทั้งโหมดแสดงข้อมูล (Viewing Mode) และโหมดแก้ไข (Editing Mode)
/// โดยในโหมดแก้ไขจะมีโครงสร้าง UI/UX ที่เหมือนกับหน้าสร้างกิจกรรม (CreateTodoForm) 1:1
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
  late bool _isCompleted;
  late bool _isEditing;

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late Color _selectedColor;
  String? _selectedIcon;
  String? _selectedCategory;
  late DateTime _eventDate;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late bool _isAllDay;

  // 🪵 รายการหมวดหมู่ปฏิทิน (อิงตามเล่มปฏิทินที่ผู้ใช้สร้างบนหิ้งจริง)
  late List<Map<String, dynamic>> _calendarBooks;
  int _selectedBookIndex = 0;

  // 🔽 สถานะเปิด/ปิด ส่วนทางเลือก (Progressive Disclosure)
  bool _showTagPicker = false;
  bool _showIconPicker = false;
  bool _showColorPicker = false;

  // ⚠️ ข้อความแจ้งเตือนข้อผิดพลาดใต้ปุ่ม และกุญแจสั่นปุ่ม (Inline Error & Shake)
  String? _errorMessage;
  final GlobalKey<CozyShakeWidgetState> _shakeKey = GlobalKey<CozyShakeWidgetState>();

  @override
  void initState() {
    super.initState();
    _isCompleted = widget.event.isCompleted;
    _isEditing = widget.initialIsEditing;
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

    // เตรียมรายการหมวดหมู่ปฏิทินจากเล่มที่ผู้ใช้สร้าง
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
          'id': widget.event.calendarId,
          'title': widget.event.calendarName.isNotEmpty ? widget.event.calendarName : 'ปฏิทินทั่วไป 🗓️',
          'color': widget.event.color,
          'defaultIcon': '🗓️',
        },
      ];
    }

    // ค้นหาตำแหน่งเล่มปฏิทินของกิจกรรมนี้
    final foundIndex = _calendarBooks.indexWhere((b) => b['id'] == widget.event.calendarId);
    if (foundIndex != -1) {
      _selectedBookIndex = foundIndex;
    } else {
      _calendarBooks.insert(0, {
        'id': widget.event.calendarId,
        'title': widget.event.calendarName.isNotEmpty ? widget.event.calendarName : 'ปฏิทินปัจจุบัน',
        'color': widget.event.color,
        'defaultIcon': '🗓️',
      });
      _selectedBookIndex = 0;
    }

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
      final book = _calendarBooks[index];
      _selectedColor = book['color'] as Color;
      if (_selectedIcon == null || _selectedIcon == '🗓️') {
        _selectedIcon = book['defaultIcon'] as String;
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

  void _toggleStatus() {
    HapticFeedback.mediumImpact();
    final newStatus = !_isCompleted;
    setState(() {
      _isCompleted = newStatus;
    });

    final updated = widget.event.copyWith(isCompleted: newStatus);
    widget.onToggleComplete(updated);

    final messenger = ScaffoldMessenger.of(context);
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
        backgroundColor: newStatus ? const Color(0xFF81B29A) : const Color(0xFF3D405B),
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

    final book = (_calendarBooks.isNotEmpty && _selectedBookIndex >= 0 && _selectedBookIndex < _calendarBooks.length)
        ? _calendarBooks[_selectedBookIndex]
        : null;

    final updated = widget.event.copyWith(
      title: title,
      description: _descriptionController.text.trim(),
      calendarId: book != null ? book['id'] as String : widget.event.calendarId,
      calendarName: book != null ? book['title'] as String : widget.event.calendarName,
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
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final String dateStr = CalendarMatrixHelper.formatThaiShortDate(_eventDate);

    return CozyModalScaffold(
      maxWidth: 390,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: _isEditing ? _buildEditingBody(context) : _buildViewingBody(context, dateStr),
    );
  }

  /// 📝 โหมดแก้ไขกิจกรรม: ปรับ UI/UX อิงตาม CreateTodoForm 1:1 เพื่อความต่อเนื่องและคุ้นเคย
  Widget _buildEditingBody(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 🏷️ 1. หัวข้อและปุ่มลบ (แทนที่ตำแหน่งของ X)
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
                    child: Text(_selectedIcon ?? '✨', style: const TextStyle(fontSize: 15)),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'แก้ไขกิจกรรม',
                  style: TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3D405B),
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
                icon: const Icon(Icons.delete_outline_rounded, size: 21, color: Color(0xFFE07A5F)),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
          ],
        ),

        const SizedBox(height: 10),

        // 📝 2. ช่องใส่ชื่อกิจกรรม (จำเป็น)
        TextField(
          controller: _titleController,
          autofocus: true,
          style: const TextStyle(fontFamily: 'Prompt', fontSize: 14, color: Color(0xFF3D405B), fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            hintText: 'ชื่อกิจกรรมหรือสิ่งที่ต้องทำ... *',
            hintStyle: const TextStyle(fontFamily: 'Prompt', fontSize: 13, color: Color(0xFFC7BEB5)),
            filled: true,
            fillColor: const Color(0xFFFAF6EE),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: _selectedColor, width: 1.8)),
          ),
        ),

        const SizedBox(height: 10),

        // 🪵 3. เลือกหมวดหมู่ปฏิทิน (อิงตาม calendars ที่ผู้ใช้สร้าง)
        const Text(
          'หมวดหมู่ปฏิทิน',
          style: TextStyle(fontFamily: 'Prompt', fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF3D405B)),
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 32,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _calendarBooks.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              final book = _calendarBooks[index];
              final isSelected = (_selectedBookIndex == index);
              final Color bColor = book['color'] as Color;

              return GestureDetector(
                onTap: () => _onBookSelected(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSelected ? bColor : const Color(0xFFFAF6EE),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: isSelected ? bColor : const Color(0xFFE5DDD3)),
                    boxShadow: isSelected
                        ? [BoxShadow(color: bColor.withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 1))]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      book['title'] as String,
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? Colors.white : const Color(0xFF3D405B),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 10),

        // ⏰ 4. แผงวันที่และเวลา (พ.ศ. ภาษาไทย + 24 ชั่วโมง)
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

        const SizedBox(height: 10),

        // ⚪ 5. ทางเลือกเพิ่มเติม (Optional Action Chips)
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            _buildOptionalChip(
              label: _selectedCategory != null && _selectedCategory!.isNotEmpty
                  ? '#$_selectedCategory'
                  : '+ หมวดหมู่ย่อย',
              isActive: _showTagPicker || (_selectedCategory != null && _selectedCategory!.isNotEmpty),
              onTap: () {
                _clearError();
                setState(() => _showTagPicker = !_showTagPicker);
              },
            ),
            _buildOptionalChip(
              label: '✨ ${_selectedIcon ?? 'ไอคอน'}',
              isActive: _showIconPicker,
              onTap: () {
                _clearError();
                setState(() => _showIconPicker = !_showIconPicker);
              },
            ),
            _buildOptionalChip(
              label: '🎨 สี',
              isActive: _showColorPicker,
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

        // 📝 6. รายละเอียด/โน้ตเพิ่มเติม (ไม่บังคับ - วางล่างสุดก่อนปุ่มบันทึก)
        TextField(
          controller: _descriptionController,
          maxLines: 2,
          style: const TextStyle(fontFamily: 'Prompt', fontSize: 12, color: Color(0xFF3D405B)),
          decoration: InputDecoration(
            hintText: '📝 รายละเอียดหรือโน้ตเพิ่มเติม (ถ้ามี)...',
            hintStyle: const TextStyle(fontFamily: 'Prompt', fontSize: 11.5, color: Color(0xFFC7BEB5)),
            filled: true,
            fillColor: const Color(0xFFFAF6EE),
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: _selectedColor, width: 1.5)),
          ),
        ),

        const SizedBox(height: 12),

        // 🔘 7. ปุ่มยกเลิก (Secondary) และปุ่มบันทึกกิจกรรม (Primary)
        CozyShakeWidget(
          key: _shakeKey,
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton(
                    onPressed: () {
                      if (widget.initialIsEditing) {
                        Navigator.pop(context);
                      } else {
                        _initEditingFields();
                        _clearError();
                        setState(() => _isEditing = false);
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFE5DDD3)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      backgroundColor: const Color(0xFFFAF6EE),
                    ),
                    child: const Text(
                      'ยกเลิก',
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF8D99AE),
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
                    onPressed: _saveEdits,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
      ],
    );
  }

  /// 👁️ โหมดแสดงรายละเอียดกิจกรรม (Viewing Mode)
  Widget _buildViewingBody(BuildContext context, String dateStr) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 🏷️ 1. หัวข้อกิจกรรม + ปุ่มปิด [X]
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
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF8D99AE)),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // 🏷️ 2. หมวดหมู่ & แท็ก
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

        const SizedBox(height: 10),

        // 📅 3. แผงวันที่ & เวลา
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

        if (widget.event.description != null && widget.event.description!.isNotEmpty) ...[
          const SizedBox(height: 10),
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

        // 🔘 4. ปุ่มแก้ไข และ Done/Undo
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
    );
  }

  Widget _buildOptionalChip({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? _selectedColor.withValues(alpha: 0.12) : const Color(0xFFFAF6EE),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? _selectedColor : const Color(0xFFE5DDD3),
            width: 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Prompt',
            fontSize: 10.5,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isActive ? _selectedColor : const Color(0xFF8D99AE),
          ),
        ),
      ),
    );
  }
}
