import 'package:flutter/material.dart';
import '../../../../core/models/calendar_style.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/edit_calendar/edit_calendar.dart';
import '../../../../core/widgets/mini_calendar_on_shelf/mini_calendar_on_shelf.dart';

/// 🎨 Modal สำหรับแก้ไขชื่อ เลือกสี เลือกรูปแบบดีไซน์ และลบปฏิทินบนหิ้ง (Edit/Delete Calendar Modal)
class EditCalendarModal extends StatefulWidget {
  final CalendarShelfItem item;
  final int index;
  final Function(String newTitle, Color newColor, CalendarStyle newStyle) onSave;
  final VoidCallback? onDelete;

  const EditCalendarModal({
    super.key,
    required this.item,
    required this.index,
    required this.onSave,
    this.onDelete,
  });

  /// ฟังก์ชันเปิด Modal แก้ไข
  static Future<void> show(
    BuildContext context, {
    required CalendarShelfItem item,
    required int index,
    required Function(String newTitle, Color newColor, CalendarStyle newStyle) onSave,
    VoidCallback? onDelete,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditCalendarModal(
        item: item,
        index: index,
        onSave: onSave,
        onDelete: onDelete,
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
    _selectedColor = widget.item.headerColor ?? AppColors.primary;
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

  void _handleDelete() {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.bgLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border),
        ),
        title: const Row(
          children: [
            Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 22),
            SizedBox(width: 8),
            Text(
              'ลบปฏิทินเล่มนี้?',
              style: TextStyle(
                fontFamily: 'Prompt',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        content: Text(
          'คุณต้องการลบ "${widget.item.title}" ออกจากหิ้งใช่หรือไม่? กิจกรรมที่ผูกอยู่จะยังคงอยู่ในระบบ',
          style: const TextStyle(fontFamily: 'Prompt', fontSize: 12.5, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('ยกเลิก', style: TextStyle(fontFamily: 'Prompt', color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogCtx); // ปิด Dialog
              Navigator.pop(context); // ปิด Modal
              widget.onDelete?.call();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('ลบปฏิทิน', style: TextStyle(fontFamily: 'Prompt', fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.bgLight,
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

              const Divider(height: 1, color: AppColors.border),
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
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _titleController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'เช่น งาน 💼, ส่วนตัว 🏠, สุขภาพ 💪',
                  hintStyle: const TextStyle(fontFamily: 'Prompt', color: AppColors.textHint),
                  filled: true,
                  fillColor: AppColors.surfaceLight,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border, width: 1),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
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

              // 🗑️ 6. ปุ่มลบปฏิทิน (ถ้ามี onDelete callback)
              if (widget.onDelete != null) ...[
                const SizedBox(height: 16),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 12),
                Center(
                  child: TextButton.icon(
                    onPressed: _handleDelete,
                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                    label: const Text(
                      'ลบปฏิทินเล่มนี้ออกจากหิ้ง',
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.error,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
