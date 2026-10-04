import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../../models/calendar_event_model.dart';
import '../../models/event_recurrence_rule.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../../models/calendar_shelf_item_model.dart';
import '../common/cozy_shake_widget.dart';
import 'calendar_book_selector.dart';
import 'cozy_color_palette_picker.dart';
import 'cozy_date_time_bar.dart';
import 'cozy_icon_picker.dart';
import 'cozy_modal_scaffold.dart';
import 'cozy_optional_chip.dart';
import 'cozy_tag_selector.dart';

/// 📝 ฟอร์มสำเร็จรูปสำหรับสร้าง Todo / กิจกรรมใหม่ (Core Reusable Form)
class CreateTodoForm extends StatefulWidget {
  final DateTime initialDate;
  final ValueChanged<CalendarEvent> onCreated;
  final List<CalendarShelfItem>? availableCalendars;
  final String? initialCalendarTitle;

  const CreateTodoForm({
    super.key,
    required this.initialDate,
    required this.onCreated,
    this.availableCalendars,
    this.initialCalendarTitle,
  });

  @override
  State<CreateTodoForm> createState() => _CreateTodoFormState();
}

class _CreateTodoFormState extends State<CreateTodoForm> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;

  late DateTime _selectedDate;
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 0);
  bool _isAllDay = false;
  EventRecurrenceRule _recurrenceRule = EventRecurrenceRule.none();

  // 🪵 รายการหมวดหมู่ปฏิทิน (อิงตามเล่มปฏิทินที่ผู้ใช้สร้างบนหิ้งจริง)
  late List<Map<String, dynamic>> _calendarBooks;

  int _selectedBookIndex = 0;
  Color _selectedColor = const Color(0xFFE07A5F);
  String? _selectedIcon;
  String? _selectedCategory;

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
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _selectedDate = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );

    // เตรียมรายการหมวดหมู่ปฏิทินจากเล่มที่ผู้ใช้สร้าง (ทำความสะอาดชื่อ ไม่ให้มีอิโมจิปฏิทินปน)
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
      _calendarBooks = [
        {
          'id': const Uuid().v4(),
          'title': 'ปฏิทินทั่วไป',
          'color': const Color(0xFFE07A5F),
          'defaultIcon': null,
        },
      ];
    }

    // เลือกลำดับหมวดหมู่ปฏิทินเริ่มต้นตาม initialCalendarTitle ถ้ามี
    if (widget.initialCalendarTitle != null && widget.initialCalendarTitle!.isNotEmpty) {
      String normalize(String s) => s
          .replaceAll(RegExp(r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE00}-\u{FE0F}]', unicode: true), '')
          .replaceAll('🗓️', '')
          .replaceAll('📅', '')
          .replaceAll('📖', '')
          .trim()
          .toLowerCase();

      final target = normalize(widget.initialCalendarTitle!);
      final matchIdx = _calendarBooks.indexWhere((b) => normalize(b['title'] as String) == target);
      if (matchIdx != -1) {
        _selectedBookIndex = matchIdx;
      }
    }

    // Auto-inherit สีและไอคอนจากหมวดหมู่ที่เลือก
    _selectedColor = _calendarBooks[_selectedBookIndex]['color'] as Color;
    _selectedIcon = _calendarBooks[_selectedBookIndex]['defaultIcon'] as String?;

    // เคลียร์ข้อความแจ้งเตือนทันทีเมื่อผู้ใช้เริ่มพิมพ์
    _titleController.addListener(_clearError);
    _descriptionController.addListener(_clearError);
  }

  @override
  void dispose() {
    _titleController.removeListener(_clearError);
    _descriptionController.removeListener(_clearError);
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _clearError() {
    if (_errorMessage != null) {
      setState(() {
        _errorMessage = null;
      });
    }
  }

  void _onBookSelected(int index) {
    _clearError();
    setState(() {
      _selectedBookIndex = index;
      final book = _calendarBooks[index];
      _selectedColor = book['color'] as Color;
      if (_selectedIcon == null || _selectedIcon == '🗓️' || _selectedIcon == '📅') {
        _selectedIcon = book['defaultIcon'] as String?;
      }
    });
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      _shakeKey.currentState?.shake();
      setState(() {
        _errorMessage = 'กรุณาระบุชื่อกิจกรรมก่อนบันทึก';
      });
      return;
    }

    final book = _calendarBooks[_selectedBookIndex];
    final String calName = (book['fullTitle'] as String?)?.isNotEmpty == true
        ? book['fullTitle'] as String
        : book['title'] as String;

    final newEvent = CalendarEvent(
      id: const Uuid().v4(), // 🚀 ใช้ Valid UUID เสมอเพื่อ Supabase Schema
      calendarId: book['id'] as String,
      calendarName: calName,
      category: _selectedCategory,
      icon: _selectedIcon,
      color: _selectedColor,
      title: title,
      description: _descriptionController.text.trim(),
      date: DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
      ),
      startTime: _isAllDay ? null : '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}',
      endTime: _isAllDay ? null : '${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}',
      isAllDay: _isAllDay,
      isCompleted: false,
      recurrenceRule: _recurrenceRule.isRecurring ? _recurrenceRule : null,
    );

    widget.onCreated(newEvent);
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return CozyModalScaffold(
      maxWidth: 390,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🏷️ 1. หัวข้อและปุ่มปิด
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
                    'สร้างกิจกรรมใหม่',
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close_rounded, size: 20, color: colors.textSecondary),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // 📜 2. ส่วนกรอกข้อมูล เลื่อนได้นุ่มนวลภายในกล่องเมื่อเปิดรายการพิเศษ (Scrollable Form Body)
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 📝 ช่องใส่ชื่อกิจกรรม (จำเป็น)
                  TextField(
                    controller: _titleController,
                    autofocus: true,
                    style: TextStyle(fontFamily: 'Prompt', fontSize: 14, color: colors.textPrimary, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      hintText: 'ชื่อกิจกรรมหรือสิ่งที่ต้องทำ... *',
                      hintStyle: TextStyle(fontFamily: 'Prompt', fontSize: 13, color: colors.textDisabled),
                      filled: true,
                      fillColor: colors.surface,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: colors.border)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: colors.border)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: _selectedColor, width: 1.8)),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 🪵 3. เลือกหมวดหมู่ปฏิทิน (อิงตาม calendars ที่ผู้ใช้สร้าง)
                  CalendarBookSelector(
                    books: _calendarBooks,
                    selectedIndex: _selectedBookIndex,
                    onBookSelected: _onBookSelected,
                  ),

                  const SizedBox(height: 10),

                  // ⏰ 4. แผงวันที่และเวลา (พ.ศ. ภาษาไทย + 24 ชั่วโมง)
                  CozyDateTimeBar(
                    date: _selectedDate,
                    onDateChanged: (d) {
                      _clearError();
                      setState(() => _selectedDate = d);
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
                        label: _selectedCategory != null ? '#$_selectedCategory' : 'หมวดหมู่ย่อย',
                        isActive: _showTagPicker || _selectedCategory != null,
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

                  // 📝 6. รายละเอียด/โน้ตเพิ่มเติม (ไม่บังคับ - วางล่างสุดก่อนปุ่มบันทึก)
                  TextField(
                    controller: _descriptionController,
                    maxLines: 2,
                    style: TextStyle(fontFamily: 'Prompt', fontSize: 12, color: colors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'รายละเอียดหรือโน้ตเพิ่มเติม (ถ้ามี)...',
                      hintStyle: TextStyle(fontFamily: 'Prompt', fontSize: 11.5, color: colors.textDisabled),
                      filled: true,
                      fillColor: colors.surface,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: colors.border)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: colors.border)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: _selectedColor, width: 1.5)),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 🔘 7. ปุ่มบันทึกกิจกรรม (ตาม Flow บนลงล่าง ไม่ล็อกที่ขอบล่าง) พร้อมสูตรโค้งนอกโค้งใน R_inner = 8
                  CozyShakeWidget(
                    key: _shakeKey,
                    child: SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: ElevatedButton(
                        onPressed: _submit,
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

                  // ⚠️ ข้อความแจ้งเตือน Error ใต้ปุ่ม (Inline Error Message)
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
          ),
        ],
      ),
    );
  }
}