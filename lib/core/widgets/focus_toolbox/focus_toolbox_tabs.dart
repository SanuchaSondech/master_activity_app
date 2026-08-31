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
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFE07A5F) : const Color(0xFFFAF6EE),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? const Color(0xFFE07A5F) : const Color(0xFFE5DDD3),
                  width: 1,
                ),
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(item['emoji']!, style: const TextStyle(fontSize: 12)),
                    const SizedBox(width: 4),
                    Text(
                      item['title']!,
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 11,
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
