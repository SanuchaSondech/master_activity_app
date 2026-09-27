import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../../models/calendar_event_model.dart';
import '../common/cozy_shake_widget.dart';
import '../mini_calendar_on_shelf/calendar_shelf.dart';
import 'cozy_color_palette_picker.dart';
import 'cozy_date_time_bar.dart';
import 'cozy_icon_picker.dart';
import 'cozy_modal_scaffold.dart';
import 'cozy_tag_selector.dart';

/// 📝 ฟอร์มสำเร็จรูปสำหรับสร้าง Todo / กิจกรรมใหม่ (Core Reusable Form)
class CreateTodoForm extends StatefulWidget {
  final DateTime initialDate;
  final ValueChanged<CalendarEvent> onCreated;
  final List<CalendarShelfItem>? availableCalendars;

  const CreateTodoForm({
    super.key,
    required this.initialDate,
    required this.onCreated,
    this.availableCalendars,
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

  // 🪵 รายการหมวดหมู่ปฏิทิน (อิงตามเล่มปฏิทินที่ผู้ใช้สร้างบนหิ้งจริง)
  late List<Map<String, dynamic>> _calendarBooks;

  int _selectedBookIndex = 0;
  Color _selectedColor = const Color(0xFFE07A5F);
  String? _selectedIcon = '🗓️';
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
    _selectedDate = widget.initialDate;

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
          'id': const Uuid().v4(),
          'title': 'ปฏิทินทั่วไป 🗓️',
          'color': const Color(0xFFE07A5F),
          'defaultIcon': '🗓️',
        },
      ];
    }

    // Auto-inherit สีและไอคอนจากหมวดหมู่แรก
    _selectedColor = _calendarBooks[0]['color'] as Color;
    _selectedIcon = _calendarBooks[0]['defaultIcon'] as String;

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
      _selectedIcon = book['defaultIcon'] as String;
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
    final newEvent = CalendarEvent(
      id: const Uuid().v4(), // 🚀 ใช้ Valid UUID เสมอเพื่อ Supabase Schema
      calendarId: book['id'] as String,
      calendarName: book['title'] as String,
      category: _selectedCategory,
      icon: _selectedIcon,
      color: _selectedColor,
      title: title,
      description: _descriptionController.text.trim(),
      date: _selectedDate,
      startTime: _isAllDay ? null : '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}',
      endTime: _isAllDay ? null : '${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}',
      isAllDay: _isAllDay,
      isCompleted: false,
    );

    widget.onCreated(newEvent);
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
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
                      child: Text(_selectedIcon ?? '✨', style: const TextStyle(fontSize: 15)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'สร้างกิจกรรมใหม่',
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3D405B),
                    ),
                  ),
                ],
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
          ),

          const SizedBox(height: 10),

          // ⚪ 5. ทางเลือกเพิ่มเติม (Optional Action Chips)
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              _buildOptionalChip(
                label: _selectedCategory != null ? '#$_selectedCategory' : '+ หมวดหมู่ย่อย',
                isActive: _showTagPicker || _selectedCategory != null,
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

          // 🔘 7. ปุ่มบันทึกกิจกรรม พร้อมอนิเมชั่นสั่นเมื่อ Error (CozyShakeWidget)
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
      ),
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
