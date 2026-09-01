import 'package:flutter/material.dart';

/// 📑 แถบสลับหมวดหมู่อุปกรณ์ (โพสต์อิท, หมุด, สติ๊กเกอร์)
class FocusToolboxTabs extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  static const List<Map<String, String>> categories = [
    {'title': 'โพสต์อิท', 'emoji': '📝'},
    {'title': 'หมุดปัก', 'emoji': '📌'},
    {'title': 'สติ๊กเกอร์', 'emoji': '✨'},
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
        final item = categories[index];

        return Expanded(
          child: GestureDetector(
            onTap: () => onTabSelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              padding: const EdgeInsets.symmetric(vertical: 4.5),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFE07A5F) : const Color(0xFFFAF6EE),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? const Color(0xFFE07A5F) : const Color(0xFFE5DDD3),
                  width: 1,
                ),
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(item['emoji']!, style: const TextStyle(fontSize: 11)),
                    const SizedBox(width: 3),
                    Text(
                      item['title']!,
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 10.5,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? Colors.white : const Color(0xFF3D405B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
