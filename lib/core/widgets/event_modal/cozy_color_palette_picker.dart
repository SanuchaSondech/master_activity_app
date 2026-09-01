import 'package:flutter/material.dart';

/// 🎨 พาเลทสี Cozy มาตรฐาน Cats & Soup
const List<Color> kCozyPalette = [
  Color(0xFFE07A5F), // Terracotta
  Color(0xFF81B29A), // Sage Green
  Color(0xFFF2CC8F), // Warm Mustard
  Color(0xFF64B5F6), // Soft Blue
  Color(0xFFBA68C8), // Soft Purple
  Color(0xFFFFB74D), // Soft Orange
  Color(0xFF4DB6AC), // Soft Teal
  Color(0xFFE57373), // Soft Rose
];

/// 🎨 Widget เลือกสีประจำกิจกรรม/เล่มปฏิทิน
class CozyColorPalettePicker extends StatelessWidget {
  final Color selectedColor;
  final ValueChanged<Color> onColorSelected;
  final List<Color> palette;
  final double circleSize;

  const CozyColorPalettePicker({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
    this.palette = kCozyPalette,
    this.circleSize = 26.0,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: palette.map((color) {
        final isSelected = (selectedColor.toARGB32() == color.toARGB32());
        return GestureDetector(
          onTap: () => onColorSelected(color),
          child: Container(
            width: circleSize,
            height: circleSize,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? const Color(0xFF3D405B) : Colors.white,
                width: isSelected ? 2.5 : 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: isSelected ? color.withValues(alpha: 0.4) : Colors.black.withValues(alpha: 0.06),
                  blurRadius: isSelected ? 4 : 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: isSelected
                ? const Center(
                    child: Icon(Icons.check_rounded, size: 14, color: Colors.white),
                  )
                : null,
          ),
        );
      }).toList(),
    );
  }
}
