import 'package:flutter/material.dart';

/// 🎯 Topmost Animated Selection Frame
/// เคลื่อนที่ด้วย Displacement Animation (Curves.easeOutCubic)
/// สกัดออกมาจาก CoreMasterCalendar ตาม Phase 2 Task 2.2.2
class SelectionFrameOverlay extends StatelessWidget {
  final int selectedCol;
  final int selectedRow;
  final double cellWidth;
  final double cellHeight;
  final int animDurationMs;

  const SelectionFrameOverlay({
    super.key,
    required this.selectedCol,
    required this.selectedRow,
    required this.cellWidth,
    required this.cellHeight,
    required this.animDurationMs,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: Duration(milliseconds: animDurationMs),
      curve: Curves.easeOutCubic, // 🚀 เร็วต้น ช้าปลาย
      left: selectedCol * cellWidth,
      top: selectedRow * cellHeight,
      width: cellWidth,
      height: cellHeight,
      child: RepaintBoundary(
        child: IgnorePointer(
          child: Container(
            margin: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              color: const Color(0xFFE07A5F).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFFE07A5F),
                width: 2.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE07A5F).withValues(alpha: 0.15),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
