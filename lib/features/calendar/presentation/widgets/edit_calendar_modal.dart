import 'package:flutter/material.dart';
import '../../../../core/models/calendar_style.dart';
import '../../../../core/theme/extensions/theme_context_x.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../../../../core/widgets/edit_calendar/edit_calendar.dart';
import '../../../../core/widgets/mini_calendar_on_shelf/mini_calendar_on_shelf.dart';
import '../../../../core/widgets/motion/motion.dart';

/// Modal สำหรับแก้ไขชื่อ เลือกสี เลือกรูปแบบดีไซน์ จัดลำดับ และลบปฏิทินบนหิ้ง (Edit/Delete Calendar Modal)
class EditCalendarModal extends StatefulWidget {
  final CalendarShelfItem item;
  final int index;
  final int totalCount;
  final Function(String newTitle, Color newColor, CalendarStyle newStyle)
  onSave;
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

  /// ฟังก์ชันเปิด Modal แก้ไข/สร้าง จากจุดกดจริง (Origin-Aware Morphing)
  static Future<void> show(
    BuildContext context, {
    required CalendarShelfItem item,
    required int index,
    int totalCount = 1,
    required Function(String newTitle, Color newColor, CalendarStyle newStyle)
    onSave,
    VoidCallback? onDelete,
    Future<void> Function(int oldIndex, int newIndex)? onReorder,
    Rect? sourceRect,
  }) {
    final screenSize = MediaQuery.of(context).size;
    final fallbackRect = Rect.fromCenter(
      center: Offset(screenSize.width / 2, screenSize.height * 0.35),
      width: 100,
      height: 120,
    );
    final originRect = sourceRect ?? fallbackRect;

    return Navigator.of(context).push(
      CozyMorphModalRoute<void>(
        sourceRect: originRect,
        targetHeight: 440.0,
        builder: (ctx) => EditCalendarModal(
          item: item,
          index: index,
          totalCount: totalCount,
          onSave: onSave,
          onDelete: onDelete,
          onReorder: onReorder,
        ),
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
    final isNewCalendar =
        widget.onDelete == null || widget.item.title == 'ปฏิทินใหม่ 📖';
    _titleController = TextEditingController(
      text: isNewCalendar ? '' : widget.item.title,
    );
    _selectedColor = widget.item.headerColor ?? const Color(0x00000000);
    _selectedStyle = widget.item.style;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_selectedColor.toARGB32() == 0) {
      _selectedColor = context.palette.primary;
    }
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
    final colors = context.colors;
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: colors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colors.border),
        ),
        title: Row(
          children: [
            Icon(Icons.delete_outline_rounded, color: colors.danger, size: 22),
            const SizedBox(width: 8),
            Text(
              'ลบปฏิทินเล่มนี้?',
              style: TextStyle(
                fontFamily: 'Prompt',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
        content: Text(
          'คุณต้องการลบ "${widget.item.title}" ออกจากหิ้งใช่หรือไม่? กิจกรรมที่ผูกอยู่กับปฏิทินเล่มนี้จะถูกลบไปด้วย',
          style: TextStyle(
            fontFamily: 'Prompt',
            fontSize: 12.5,
            color: colors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(
              'ยกเลิก',
              style: TextStyle(
                fontFamily: 'Prompt',
                color: colors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogCtx); // ปิด Dialog
              Navigator.pop(context); // ปิด Modal
              widget.onDelete?.call();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.danger,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'ลบปฏิทิน',
              style: TextStyle(
                fontFamily: 'Prompt',
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bool isEditMode = widget.onDelete != null;

    return Container(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.border, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: colors.woodDark.withValues(alpha: 0.20),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🪵 1. Header Bar (Pinned Header - ล็อกส่วนหัวไม่ให้เลื่อนตาม)
          EditCalendarHeader(
            title: isEditMode ? 'ปรับแต่งปฏิทิน' : 'สร้างปฏิทินใหม่',
            onClose: () => Navigator.pop(context),
            onDelete: isEditMode ? _handleDelete : null,
          ),

          Divider(height: 1, color: colors.border),
          const SizedBox(height: 10),

          // 📜 2. ส่วนกรอกข้อมูล เลื่อนได้นุ่มนวล (Scrollable Body)
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🖼️ Live Preview ปฏิทินจิ๋ว พร้อมปุ่ม < > สลับลำดับในโหมดแก้ไข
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

                  const SizedBox(height: 14),

                  // 🏷️ ช่องกรอกชื่อปฏิทิน
                  Text(
                    'ชื่อปฏิทิน',
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _titleController,
                    autofocus:
                        widget.item.title.isEmpty || widget.onDelete == null,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'กรุณาใส่ชื่อปฏิทินของคุณ',
                      hintStyle: TextStyle(
                        fontFamily: 'Prompt',
                        color: colors.textHint,
                        fontSize: 13,
                      ),
                      filled: true,
                      fillColor: colors.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: colors.border, width: 1),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: colors.border, width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: colors.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 📅 แถบสไลด์เลือกดีไซน์ปฏิทิน SVG
                  EditCalendarStyleCarousel(
                    selectedStyle: _selectedStyle,
                    onStyleSelected: (style) =>
                        setState(() => _selectedStyle = style),
                  ),

                  const SizedBox(height: 14),

                  // 🎨 จานสีธีมปฏิทิน
                  EditCalendarPalettePicker(
                    selectedColor: _selectedColor,
                    onColorSelected: (color) =>
                        setState(() => _selectedColor = color),
                  ),

                  const SizedBox(height: 14),

                  // 💾 3. ปุ่มบันทึกด้านล่างสุดตามลำดับขั้นตอน UX (เลื่อนตามเนื้อหา ไม่ล็อกขอบล่าง)
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.buttonPrimaryText,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'บันทึก',
                        style: TextStyle(
                          fontFamily: 'Prompt',
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}