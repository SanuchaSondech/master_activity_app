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
        scale: isDragging ? 1.08 : (isSelected ? 1.02 : 1.0),
        duration: const Duration(milliseconds: 180),
        curve: Curves.elasticOut,
        child: AnimatedRotation(
          turns: isDragging ? (3.5 / 360) : 0.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutQuad,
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
                      color: isDragging ? Colors.black.withValues(alpha: 0.28) : const Color(0x14000000),
                      blurRadius: isDragging ? 16 : 5,
                      offset: isDragging ? const Offset(0, 12) : const Offset(1, 2),
                    ),
                  ],
                ),
              child: isEditing && textController != null && focusNode != null
                  ? TextField(
                      controller: textController,
                      focusNode: focusNode,
                      maxLines: null,
                      expands: true,
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: (element.width * 0.085).clamp(13.0, 16.5),
                        color: const Color(0xFF3D405B),
                        height: 1.35,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        hintText: 'แตะพิมพ์ข้อความ...',
                        hintStyle: TextStyle(
                          fontFamily: 'Prompt',
                          fontSize: (element.width * 0.085).clamp(13.0, 16.5),
                          color: const Color(0xFF9E9E9E),
                          height: 1.35,
                        ),
                      ),
                      onChanged: onTextChanged,
                      onTapOutside: (_) => onTapOutsideText?.call(),
                    )
                  : SizedBox.expand(
                      child: Text(
                        (element.content != null && element.content!.trim().isNotEmpty)
                            ? element.content!
                            : 'แตะพิมพ์ข้อความ...',
                        style: TextStyle(
                          fontFamily: 'Prompt',
                          fontSize: (element.width * 0.085).clamp(13.0, 16.5),
                          color: (element.content != null && element.content!.trim().isNotEmpty)
                              ? const Color(0xFF3D405B)
                              : const Color(0xFF9E9E9E),
                          height: 1.35,
                        ),
                        overflow: TextOverflow.fade,
                      ),
                    ),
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
      ),
    );
  }

  /// 📍 2. หมุดตกแต่ง
  Widget _buildPin() {
    final iconOrAsset = element.iconOrAsset ?? AppAssets.pin.classic;
    final isSvg = iconOrAsset.endsWith('.svg');

    return GestureDetector(
      onTap: onTap,
      onLongPressStart: onLongPressStart,
      onLongPressMoveUpdate: onLongPressMoveUpdate,
      onLongPressEnd: (_) => onLongPressEnd(),
      child: AnimatedScale(
        scale: isDragging ? 1.25 : (isSelected ? 1.15 : 1.0),
        duration: const Duration(milliseconds: 180),
        curve: Curves.elasticOut,
        child: AnimatedRotation(
          turns: isDragging ? (3.5 / 360) : 0.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutQuad,
          child: Container(
            width: element.width,
            height: element.height,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? const Color(0xFFE07A5F).withValues(alpha: 0.18) : Colors.transparent,
              border: isSelected ? Border.all(color: const Color(0xFFE07A5F), width: 1.5) : null,
              boxShadow: isDragging
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 14,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: isSvg
                  ? SvgPicture.asset(
                      iconOrAsset,
                      width: element.width * 0.9,
                      height: element.height * 0.9,
                      fit: BoxFit.contain,
                    )
                  : Text(
                      iconOrAsset,
                      style: TextStyle(fontSize: element.width * 0.55),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  /// ✨ 3. สติ๊กเกอร์ตกแต่ง
  Widget _buildSticker() {
    final iconOrAsset = element.iconOrAsset ?? AppAssets.sticker.sparkle;
    final isSvg = iconOrAsset.endsWith('.svg');

    return GestureDetector(
      onTap: onTap,
      onLongPressStart: onLongPressStart,
      onLongPressMoveUpdate: onLongPressMoveUpdate,
      onLongPressEnd: (_) => onLongPressEnd(),
      child: AnimatedScale(
        scale: isDragging ? 1.08 : (isSelected ? 1.04 : 1.0),
        duration: const Duration(milliseconds: 180),
        curve: Curves.elasticOut,
        child: AnimatedRotation(
          turns: isDragging ? (3.5 / 360) : 0.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutQuad,
          child: Container(
            width: element.width,
            height: element.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: isSelected ? const Color(0xFFE07A5F).withValues(alpha: 0.12) : Colors.transparent,
              border: isSelected ? Border.all(color: const Color(0xFFE07A5F), width: 1.5) : null,
              boxShadow: isDragging
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 14,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : null,
            ),
            child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: isSvg
                    ? SvgPicture.asset(
                        iconOrAsset,
                        width: element.width * 0.94,
                        height: element.height * 0.94,
                        fit: BoxFit.contain,
                      )
                    : Text(
                        iconOrAsset,
                        style: TextStyle(fontSize: element.width * 0.58),
                      ),
              ),

              // 📐 ปุ่มจับ Resize เมื่อเลือกสติ๊กเกอร์
              if (isSelected && onResizeWidth != null)
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: GestureDetector(
                    onPanUpdate: (details) {
                      final delta = (details.delta.dx + details.delta.dy) / 2;
                      final newWidth = (element.width + delta).clamp(70.0, 240.0);
                      onResizeWidth!(newWidth);
                    },
                    onPanEnd: (_) => onResizeEnd?.call(),
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE07A5F),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 3,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.open_in_full_rounded, size: 12, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
