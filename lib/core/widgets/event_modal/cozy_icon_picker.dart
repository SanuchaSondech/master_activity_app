import 'package:flutter/material.dart';

/// 🐱 รายการไอคอนอิโมจิเริ่มต้นสำหรับกิจกรรม
const List<String> kDefaultEventIcons = [
  '💼', '🐱', '🏠', '✈️', '📚', '💪', '🛒', '💰', '⭐', '☕', '🎨', '🎮', '💊', '🚗', '🌱', '🎂',
];

/// ✨ Widget เลือกไอคอนสัญลักษณ์แบบแนวนอน
class CozyIconPicker extends StatelessWidget {
  final String? selectedIcon;
  final ValueChanged<String> onIconSelected;
  final List<String> icons;
  final Color primaryColor;
  final double itemSize;

  const CozyIconPicker({
    super.key,
    required this.selectedIcon,
    required this.onIconSelected,
    this.icons = kDefaultEventIcons,
    this.primaryColor = const Color(0xFFE07A5F),
    this.itemSize = 34.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: itemSize + 4,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: icons.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final icon = icons[index];
          final isSelected = (selectedIcon == icon);

          return GestureDetector(
            onTap: () => onIconSelected(icon),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: itemSize,
              height: itemSize,
              decoration: BoxDecoration(
                color: isSelected ? primaryColor.withValues(alpha: 0.15) : const Color(0xFFFAF6EE),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? primaryColor : const Color(0xFFE5DDD3),
                  width: isSelected ? 2.0 : 1.0,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: 0.25),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  icon,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
