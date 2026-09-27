import 'package:flutter/material.dart';
import '../../../../core/models/calendar_style.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/edit_calendar/edit_calendar.dart';
import '../../../../core/widgets/mini_calendar_on_shelf/mini_calendar_on_shelf.dart';

/// 🎨 Modal สำหรับแก้ไขชื่อ เลือกสี เลือกรูปแบบดีไซน์ จัดลำดับ และลบปฏิทินบนหิ้ง (Edit/Delete Calendar Modal)
class EditCalendarModal extends StatefulWidget {
  final CalendarShelfItem item;
  final int index;
  final int totalCount;
  final Function(String newTitle, Color newColor, CalendarStyle newStyle) onSave;
  final VoidCallback? onDelete;
  final Future<void> Function(int oldIndex, int newIndex)? onReorder;

  const EditCalendarModal({
    super.key,
    required this.item,
    required this.index,
    this.totalCount = 1,
    required this.onSave,
    this.onDelete,
    this.onReorder,
  });

  /// ฟังก์ชันเปิด Modal แก้ไข/สร้าง
  static Future<void> show(
    BuildContext context, {
    required CalendarShelfItem item,
    required int index,
    int totalCount = 1,
    required Function(String newTitle, Color newColor, CalendarStyle newStyle) onSave,
    VoidCallback? onDelete,
    Future<void> Function(int oldIndex, int newIndex)? onReorder,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditCalendarModal(
        item: item,
        index: index,
        totalCount: totalCount,
        onSave: onSave,
        onDelete: onDelete,
        onReorder: onReorder,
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
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.index;
    // 💡 เริ่มต้นเป็นช่องว่างโล่งๆ สำหรับปฏิทินใหม่ เพื่อ UX ที่ดี ไม่ต้องลบก่อนพิมพ์
    final isNewCalendar = widget.onDelete == null || widget.item.title == 'ปฏิทินใหม่ 📖';
    _titleController = TextEditingController(text: isNewCalendar ? '' : widget.item.title);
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
    // ถ้าผู้ใช้ไม่ได้ระบุชื่อ ให้ใช้ชื่อเริ่มต้น
    final finalTitle = trimmed.isNotEmpty ? trimmed : 'ปฏิทินของฉัน 📅';
    widget.onSave(finalTitle, _selectedColor, _selectedStyle);
    Navigator.pop(context);
  }

  void _handleMoveLeft() async {
    if (_currentIndex > 0) {
      final oldIdx = _currentIndex;
      final newIdx = _currentIndex - 1;
      setState(() {
        _currentIndex = newIdx;
      });
      await widget.onReorder?.call(oldIdx, newIdx);
    }
  }

  void _handleMoveRight() async {
    if (_currentIndex < widget.totalCount - 1) {
      final oldIdx = _currentIndex;
      final newIdx = _currentIndex + 1;
      setState(() {
        _currentIndex = newIdx;
      });
      await widget.onReorder?.call(oldIdx, newIdx);
    }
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
          'คุณต้องการลบ "${widget.item.title}" ออกจากหิ้งใช่หรือไม่? กิจกรรมที่ผูกอยู่กับปฏิทินเล่มนี้จะถูกลบไปด้วย',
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
    final bool isEditMode = widget.onDelete != null;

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
              // 🪵 1. Header Bar (X ปิด / Title / ถังขยะลบในโหมดแก้ไข)
              EditCalendarHeader(
                title: isEditMode ? 'ปรับแต่งปฏิทิน' : 'สร้างปฏิทินใหม่',
                onClose: () => Navigator.pop(context),
                onDelete: isEditMode ? _handleDelete : null,
              ),

              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 14),

              // 🖼️ 2. Live Preview ปฏิทินจิ๋ว พร้อมปุ่ม < > สลับลำดับในโหมดแก้ไข
              EditCalendarPreview(
                style: _selectedStyle,
                headerColor: _selectedColor,
                title: _titleController.text,
                showOrderControls: isEditMode && widget.totalCount > 1,
                canMoveLeft: _currentIndex > 0,
                canMoveRight: _currentIndex < widget.totalCount - 1,
                currentIndex: _currentIndex,
                totalCount: widget.totalCount,
                onMoveLeft: _handleMoveLeft,
                onMoveRight: _handleMoveRight,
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
                autofocus: widget.item.title.isEmpty || widget.onDelete == null,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'กรุณาใส่ชื่อปฏิทินของคุณ',
                  hintStyle: const TextStyle(fontFamily: 'Prompt', color: AppColors.textHint, fontSize: 13),
                  filled: true,
                  fillColor: AppColors.surfaceLight,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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

              const SizedBox(height: 22),

              // 💾 6. ปุ่มบันทึกด้านล่างสุดตามลำดับ UX
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text(
                    'บันทึก',
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
