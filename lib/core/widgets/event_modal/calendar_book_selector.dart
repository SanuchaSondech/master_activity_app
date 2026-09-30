import 'package:flutter/material.dart';

import 'package:master_activity_app/core/theme/theme.dart';

/// 📚 แถบเลือกเล่มปฏิทินแบบแนวนอน (Reusable Calendar Book Selector)
/// ใช้ร่วมกันระหว่าง EventEditForm, CreateTodoForm, และ Event Modal อื่นๆ
class CalendarBookSelector extends StatelessWidget {
  final List<Map<String, dynamic>> books;
  final int selectedIndex;
  final ValueChanged<int> onBookSelected;

  const CalendarBookSelector({
    super.key,
    required this.books,
    required this.selectedIndex,
    required this.onBookSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) return const SizedBox.shrink();
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'หมวดหมู่ปฏิทิน',
          style: TextStyle(
            fontFamily: 'Prompt',
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 32,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: books.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              final book = books[index];
              final isSelected = (selectedIndex == index);
              final Color bColor = book['color'] as Color? ?? colors.primary;
              final String rawTitle = book['title'] as String? ?? 'ปฏิทิน';
              final String title = rawTitle
                  .replaceAll('🗓️', '')
                  .replaceAll('📅', '')
                  .replaceAll('📖', '')
                  .trim();

              return GestureDetector(
                onTap: () => onBookSelected(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSelected ? bColor : colors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected ? bColor : colors.border,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: bColor.withValues(alpha: 0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? Colors.white : colors.textPrimary,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}