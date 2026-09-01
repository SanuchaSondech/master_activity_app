import 'package:flutter/material.dart';
import '../../../../core/models/focus_canvas_element_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/focus_toolbox/focus_toolbox.dart';

/// 🧰 คอมโพเนนต์ถาดเครื่องมือโฟกัสส่วนล่าง (Contextual Toolbox Dock)
/// ประกอบจากชิ้นส่วนย่อยใน `core/widgets/focus_toolbox/`
/// รองรับการแปลงเป็นแท็บถังขยะอัตโนมัติเมื่อกดค้างลากชิ้นส่วน (Drag-to-Trash)
class FocusToolboxDock extends StatefulWidget {
  final int currentElementCount;
  final int maxQuota;
  final ValueChanged<FocusCanvasElement> onAddElement;
  final VoidCallback onDeleteSelected;
  final bool hasSelection;
  final bool isDragging;
  final bool isDropTargetActive;
  final VoidCallback onExitFocus;

  const FocusToolboxDock({
    super.key,
    required this.currentElementCount,
    this.maxQuota = 3,
    required this.onAddElement,
    required this.onDeleteSelected,
    this.hasSelection = false,
    this.isDragging = false,
    this.isDropTargetActive = false,
    required this.onExitFocus,
  });

  @override
  State<FocusToolboxDock> createState() => _FocusToolboxDockState();
}

class _FocusToolboxDockState extends State<FocusToolboxDock> {
  int _selectedCategoryIndex = 0;

  void _handleAddPostit(Color color) {
    if (_checkQuota()) {
      widget.onAddElement(
        FocusCanvasElement(
          id: 'postit_${DateTime.now().millisecondsSinceEpoch}',
          type: FocusElementType.postit,
          date: DateTime.now(),
          centerX: 160.0,
          centerY: 140.0,
          width: 145.0,
          color: color,
          content: '• โน้ตใหม่ 📝',
        ),
      );
    }
  }

  void _handleAddPin(Color color, String emoji) {
    if (_checkQuota()) {
      widget.onAddElement(
        FocusCanvasElement(
          id: 'pin_${DateTime.now().millisecondsSinceEpoch}',
          type: FocusElementType.pin,
          date: DateTime.now(),
          centerX: 160.0,
          centerY: 140.0,
          width: 44.0,
          color: color,
          iconOrAsset: emoji,
        ),
      );
    }
  }

  void _handleAddSticker(String emoji) {
    if (_checkQuota()) {
      widget.onAddElement(
        FocusCanvasElement(
          id: 'sticker_${DateTime.now().millisecondsSinceEpoch}',
          type: FocusElementType.sticker,
          date: DateTime.now(),
          centerX: 160.0,
          centerY: 140.0,
          width: 48.0,
          iconOrAsset: emoji,
        ),
      );
    }
  }

  bool _checkQuota() {
    if (widget.currentElementCount >= widget.maxQuota) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'มีองค์ประกอบบนกระดานครบ ${widget.maxQuota} ชิ้นแล้ว (จำกัด ${widget.maxQuota} ชิ้นสำหรับผู้ใช้ฟรี ✨)',
            style: const TextStyle(fontFamily: 'Prompt', fontSize: 12),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final bool showTrashMode = widget.isDragging || widget.isDropTargetActive;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: showTrashMode
              ? (widget.isDropTargetActive ? AppColors.error : const Color(0xFFE57373))
              : AppColors.border,
          width: showTrashMode ? 2.0 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: showTrashMode
                ? (widget.isDropTargetActive ? const Color(0x33E53935) : const Color(0x18E57373))
                : const Color(0x0A000000),
            blurRadius: showTrashMode ? 14 : 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: showTrashMode
            ? FocusToolboxDropTray(
                key: const ValueKey('trash_mode'),
                isHovered: widget.isDropTargetActive,
              )
            : Column(
                key: const ValueKey('normal_toolbox_mode'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FocusToolboxHeader(
                    currentElementCount: widget.currentElementCount,
                    maxQuota: widget.maxQuota,
                    hasSelection: widget.hasSelection,
                    onDeleteSelected: widget.onDeleteSelected,
                    onExitFocus: widget.onExitFocus,
                  ),

                  const SizedBox(height: 5),

                  FocusToolboxTabs(
                    selectedIndex: _selectedCategoryIndex,
                    onTabSelected: (index) => setState(() => _selectedCategoryIndex = index),
                  ),

                  const SizedBox(height: 5),

                  Expanded(
                    child: FocusToolboxPalette(
                      selectedCategoryIndex: _selectedCategoryIndex,
                      onAddPostit: _handleAddPostit,
                      onAddPin: _handleAddPin,
                      onAddSticker: _handleAddSticker,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
