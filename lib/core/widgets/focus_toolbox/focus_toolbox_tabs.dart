import 'package:flutter/material.dart';

/// 📑 แถบสลับหมวดหมู่อุปกรณ์ (โพสต์อิท, หมุด, สติ๊กเกอร์)
class FocusToolboxTabs extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  static const List<String> categories = [
    'โพสต์อิท',
    'หมุดปัก',
    'สติ๊กเกอร์',
  ];

  const FocusToolboxTabs({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(categories.length, (index) {
        final isSelected = (selectedIndex == index);
        final title = categories[index];

        return Expanded(
          child: GestureDetector(
            onTap: () => onTabSelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              padding: const EdgeInsets.symmetric(vertical: 5.5),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFE07A5F) : const Color(0xFFFAF6EE),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? const Color(0xFFE07A5F) : const Color(0xFFE5DDD3),
                  width: 1,
                ),
              ),
              child: Center(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF3D405B),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
