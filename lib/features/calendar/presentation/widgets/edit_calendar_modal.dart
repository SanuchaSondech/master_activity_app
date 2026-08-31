import 'package:flutter/material.dart';
import '../../../../core/models/calendar_style.dart';
import '../../../../core/widgets/edit_calendar/edit_calendar.dart';
import '../../../../core/widgets/mini_calendar_on_shelf/mini_calendar_on_shelf.dart';

/// 🎨 Modal สำหรับแก้ไขชื่อ เลือกสี และเลือกรูปแบบดีไซน์ปฏิทินบนหิ้ง (Edit Calendar Modal)
/// ประกอบจากชิ้นส่วนย่อยใน `core/widgets/edit_calendar_modal/`
class EditCalendarModal extends StatefulWidget {
  final CalendarShelfItem item;
  final int index;
  final Function(String newTitle, Color newColor, CalendarStyle newStyle) onSave;

  const EditCalendarModal({
    super.key,
    required this.item,
    required this.index,
    required this.onSave,
  });

  /// ฟังก์ชันเปิด Modal แก้ไข
  static Future<void> show(
    BuildContext context, {
    required CalendarShelfItem item,
    required int index,
    required Function(String newTitle, Color newColor, CalendarStyle newStyle) onSave,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditCalendarModal(
        item: item,
        index: index,
        onSave: onSave,
      ),
    );
  }

  @override
  State<EditCalendarModal> createState() => _EditCalendarModalState();
}

class _EditCalendarModalState extends State<EditCalendarModal> {
  late TextEditingController _titleController;
  late Color _selectedColor;
  late CalendarStyle _selectedStyle;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.item.title);
    _selectedColor = widget.item.headerColor ?? const Color(0xFFE07A5F);
    _selectedStyle = widget.item.style;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final trimmed = _titleController.text.trim();
    if (trimmed.isNotEmpty) {
      widget.onSave(trimmed, _selectedColor, _selectedStyle);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFFFFDF7),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 12,
              offset: Offset(0, -3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🪵 1. Header Bar (ยกเลิก / ปรับแต่งปฏิทิน / บันทึก)
              EditCalendarHeader(
                onCancel: () => Navigator.pop(context),
                onSave: _handleSave,
              ),

              const Divider(height: 1, color: Color(0xFFE5DDD3)),
              const SizedBox(height: 14),

              // 🖼️ 2. Live Preview ปฏิทินจิ๋ว
              EditCalendarPreview(
                style: _selectedStyle,
                headerColor: _selectedColor,
                title: _titleController.text,
              ),

              const SizedBox(height: 16),

              // 🏷️ 3. ช่องกรอกชื่อปฏิทิน
              const Text(
                'ชื่อปฏิทิน',
                style: TextStyle(
                  fontFamily: 'Prompt',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3D405B),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _titleController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'เช่น งาน 💼, ส่วนตัว 🏠, สุขภาพ 💪',
                  hintStyle: const TextStyle(fontFamily: 'Prompt', color: Color(0xFFB0A8A0)),
                  filled: true,
                  fillColor: const Color(0xFFFAF6EE),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE5DDD3), width: 1),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE5DDD3), width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE07A5F), width: 1.5),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 📅 4. แถบสไลด์เลือกดีไซน์ปฏิทิน SVG
              EditCalendarStyleCarousel(
                selectedStyle: _selectedStyle,
                onStyleSelected: (style) => setState(() => _selectedStyle = style),
              ),

              const SizedBox(height: 16),

              // 🎨 5. จานสีธีมปฏิทิน
              EditCalendarPalettePicker(
                selectedColor: _selectedColor,
                onColorSelected: (color) => setState(() => _selectedColor = color),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
