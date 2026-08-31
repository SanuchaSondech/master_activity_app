import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../models/focus_canvas_element_model.dart';
import '../../../utils/app_assets.dart';

/// 🧩 Component สำหรับเรนเดอร์ชิ้นส่วนแต่ละชิ้นบน Focus Canvas (Post-it, Pin, Sticker)
class FocusCanvasElementItem extends StatelessWidget {
  final FocusCanvasElement element;
  final bool isSelected;
  final bool isDragging;
  final bool isEditing;
  final TextEditingController? textController;
  final FocusNode? focusNode;
  final VoidCallback onTap;
  final GestureLongPressStartCallback onLongPressStart;
  final GestureLongPressMoveUpdateCallback onLongPressMoveUpdate;
  final VoidCallback onLongPressEnd;
  final ValueChanged<String>? onTextChanged;
  final VoidCallback? onTapOutsideText;
  final ValueChanged<double>? onResizeWidth;
  final VoidCallback? onResizeEnd;

  const FocusCanvasElementItem({
    super.key,
    required this.element,
    required this.isSelected,
    required this.isDragging,
    required this.isEditing,
    this.textController,
    this.focusNode,
    required this.onTap,
    required this.onLongPressStart,
    required this.onLongPressMoveUpdate,
    required this.onLongPressEnd,
    this.onTextChanged,
    this.onTapOutsideText,
    this.onResizeWidth,
    this.onResizeEnd,
  });

  @override
  Widget build(BuildContext context) {
    switch (element.type) {
      case FocusElementType.postit:
        return _buildPostit();
      case FocusElementType.pin:
        return _buildPin();
      case FocusElementType.sticker:
        return _buildSticker();
    }
  }

  /// 📄 1. แผ่นโพสต์อิท
  Widget _buildPostit() {
    return GestureDetector(
      onTap: onTap,
      onLongPressStart: onLongPressStart,
      onLongPressMoveUpdate: onLongPressMoveUpdate,
      onLongPressEnd: (_) => onLongPressEnd(),
      child: AnimatedScale(
        scale: isDragging ? 1.05 : (isSelected ? 1.02 : 1.0),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: element.width,
              height: element.height,
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
              decoration: BoxDecoration(
                color: element.color ?? const Color(0xFFFEF9C3),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isEditing
                      ? const Color(0xFFE07A5F)
                      : (isSelected ? const Color(0xFF3D405B) : const Color(0xFFE5DDD3)),
                  width: (isEditing || isSelected) ? 1.8 : 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDragging ? Colors.black26 : const Color(0x14000000),
                    blurRadius: isDragging ? 12 : 5,
                    offset: isDragging ? const Offset(2, 6) : const Offset(1, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '📌 โน้ต:',
                        style: TextStyle(
                          fontFamily: 'Prompt',
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3D405B),
                        ),
                      ),
                      if (isEditing)
                        const Text(
                          'กำลังพิมพ์ ✏️',
                          style: TextStyle(
                            fontFamily: 'Prompt',
                            fontSize: 8.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE07A5F),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Expanded(
                    child: isEditing && textController != null && focusNode != null
                        ? TextField(
                            controller: textController,
                            focusNode: focusNode,
                            maxLines: null,
                            expands: true,
                            style: TextStyle(
                              fontFamily: 'Prompt',
                              fontSize: (element.width * 0.062).clamp(9.0, 12.0),
                              color: const Color(0xFF3D405B),
                              height: 1.3,
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                              hintText: 'แตะพิมพ์โน้ต...',
                            ),
                            onChanged: onTextChanged,
                            onTapOutside: (_) => onTapOutsideText?.call(),
                          )
                        : Text(
                            element.content?.isEmpty ?? true ? 'แตะพิมพ์ข้อความ...' : element.content!,
                            style: TextStyle(
                              fontFamily: 'Prompt',
                              fontSize: (element.width * 0.062).clamp(9.0, 12.0),
                              color: const Color(0xFF3D405B),
                              height: 1.3,
                            ),
                            overflow: TextOverflow.fade,
                          ),
                  ),
                ],
              ),
            ),

            // 📍 หมุดด้านบน
            Positioned(
              top: -6,
              left: element.width / 2 - 7,
              child: SvgPicture.asset(AppAssets.pinSvg, width: 14, height: 14),
            ),

            // 📐 ปุ่มจับ Resize
            if (!isEditing && onResizeWidth != null)
              Positioned(
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onPanUpdate: (details) {
                    final delta = (details.delta.dx + details.delta.dy) / 2;
                    final newWidth = (element.width + delta).clamp(110.0, 240.0);
                    onResizeWidth!(newWidth);
                  },
                  onPanEnd: (_) => onResizeEnd?.call(),
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: Color(0x33000000),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(6),
                        bottomRight: Radius.circular(10),
                      ),
                    ),
                    child: const Icon(Icons.filter_list_rounded, size: 12, color: Color(0xFF3D405B)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 📍 2. หมุดตกแต่ง
  Widget _buildPin() {
    return GestureDetector(
      onTap: onTap,
      onLongPressStart: onLongPressStart,
      onLongPressMoveUpdate: onLongPressMoveUpdate,
      onLongPressEnd: (_) => onLongPressEnd(),
      child: AnimatedScale(
        scale: isDragging ? 1.25 : (isSelected ? 1.15 : 1.0),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        child: Container(
          width: element.width,
          height: element.height,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isSelected ? const Color(0xFFE07A5F).withValues(alpha: 0.2) : Colors.transparent,
            border: isSelected ? Border.all(color: const Color(0xFFE07A5F), width: 1.5) : null,
          ),
          child: Center(
            child: Text(
              element.iconOrAsset ?? '📍',
              style: TextStyle(fontSize: element.width * 0.55),
            ),
          ),
        ),
      ),
    );
  }

  /// ✨ 3. สติ๊กเกอร์ตกแต่ง
  Widget _buildSticker() {
    return GestureDetector(
      onTap: onTap,
      onLongPressStart: onLongPressStart,
      onLongPressMoveUpdate: onLongPressMoveUpdate,
      onLongPressEnd: (_) => onLongPressEnd(),
      child: AnimatedScale(
        scale: isDragging ? 1.25 : (isSelected ? 1.15 : 1.0),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        child: Container(
          width: element.width,
          height: element.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: isSelected ? const Color(0xFFE07A5F).withValues(alpha: 0.15) : Colors.transparent,
            border: isSelected ? Border.all(color: const Color(0xFFE07A5F), width: 1.5) : null,
          ),
          child: Center(
            child: Text(
              element.iconOrAsset ?? '⭐',
              style: TextStyle(fontSize: element.width * 0.58),
            ),
          ),
        ),
      ),
    );
  }
}
