import 'package:flutter/material.dart';

/// 🎨 จานสีโทน Cozy ให้เลือกเปลี่ยนสำหรับปฏิทิน
class EditCalendarPalettePicker extends StatelessWidget {
  final Color selectedColor;
  final ValueChanged<Color> onColorSelected;

  static const List<Color> palette = [
    Color(0xFFE07A5F), // Terracotta Orange
    Color(0xFF81B29A), // Sage Green
    Color(0xFF64B5F6), // Sky Blue
    Color(0xFFF4A261), // Warm Gold
    Color(0xFFB39DDB), // Lavender Purple
    Color(0xFFE57373), // Dusty Rose
    Color(0xFF4DB6AC), // Mint Teal
    Color(0xFFBA68C8), // Orchid Violet
  ];

  const EditCalendarPalettePicker({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'เลือกสีธีมปฏิทิน',
          style: TextStyle(
            fontFamily: 'Prompt',
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF3D405B),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: palette.map((color) {
            final isSelected = (selectedColor.toARGB32() == color.toARGB32());
            return GestureDetector(
              onTap: () => onColorSelected(color),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? const Color(0xFF3D405B) : Colors.white,
                    width: isSelected ? 2.8 : 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.35),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: isSelected
                    ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
