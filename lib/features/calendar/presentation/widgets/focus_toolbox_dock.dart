import 'package:flutter/material.dart';
import '../../../../core/models/focus_canvas_element_model.dart';
import '../../../../core/widgets/focus_toolbox/focus_toolbox.dart';

/// 🧰 คอมโพเนนต์ถาดเครื่องมือโฟกัสส่วนล่าง (Contextual Toolbox Dock)
/// ประกอบจากชิ้นส่วนย่อยใน `core/widgets/focus_toolbox/`
class FocusToolboxDock extends StatefulWidget {
  final int currentElementCount;
  final int maxQuota;
  final ValueChanged<FocusCanvasElement> onAddElement;
  final VoidCallback onDeleteSelected;
  final bool hasSelection;
  final bool isDropTargetActive;
  final VoidCallback onExitFocus;

  const FocusToolboxDock({
    super.key,
    required this.currentElementCount,
    this.maxQuota = 3,
    required this.onAddElement,
    required this.onDeleteSelected,
    this.hasSelection = false,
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
          backgroundColor: const Color(0xFFE07A5F),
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
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.isDropTargetActive ? const Color(0xFFE57373) : const Color(0xFFE5DDD3),
          width: widget.isDropTargetActive ? 2.0 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.isDropTargetActive
                ? const Color(0x22E57373)
                : const Color(0x0A000000),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🧰 1. Header
          FocusToolboxHeader(
            currentElementCount: widget.currentElementCount,
            maxQuota: widget.maxQuota,
            hasSelection: widget.hasSelection,
            onDeleteSelected: widget.onDeleteSelected,
            onExitFocus: widget.onExitFocus,
          ),

          const SizedBox(height: 8),

          // 📑 2. Tabs
          FocusToolboxTabs(
            selectedIndex: _selectedCategoryIndex,
            onTabSelected: (index) => setState(() => _selectedCategoryIndex = index),
          ),

          const SizedBox(height: 8),

          // 🎨 3. ถาดอุปกรณ์ หรือ โซนรับชิ้นส่วน Drag-to-Return (สลับกันใน Expanded ไม่เบียดพื้นที่)
          Expanded(
            child: widget.isDropTargetActive
                ? const FocusToolboxDropTray(isActive: true)
                : FocusToolboxPalette(
                    selectedCategoryIndex: _selectedCategoryIndex,
                    onAddPostit: _handleAddPostit,
                    onAddPin: _handleAddPin,
                    onAddSticker: _handleAddSticker,
                  ),
          ),
        ],
      ),
    );
  }
}
