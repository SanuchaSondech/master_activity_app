import 'package:flutter/material.dart';

/// 📁 รายการแท็กหมวดหมู่ย่อยเริ่มต้น
const List<String> kDefaultSubCategories = [
  'ทั่วไป', 'ประชุม', 'ส่งงาน', 'งานด่วน', 'อ่านหนังสือ', 'ซื้อของ', 'ออกกำลังกาย', 'พบแพทย์', 'ท่องเที่ยว',
];

/// 🏷️ Widget เลือกและจัดการแท็กหมวดหมู่ย่อย (Sub-Category Tag Chips)
class CozyTagSelector extends StatelessWidget {
  final String? selectedCategory;
  final ValueChanged<String?> onCategorySelected;
  final List<String> categories;
  final Color primaryColor;

  const CozyTagSelector({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
    this.categories = kDefaultSubCategories,
    this.primaryColor = const Color(0xFFE07A5F),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = (selectedCategory == cat || (selectedCategory == null && cat == 'ทั่วไป'));

          return GestureDetector(
            onTap: () {
              onCategorySelected(cat == 'ทั่วไป' ? null : cat);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? primaryColor : const Color(0xFFFAF6EE),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? primaryColor : const Color(0xFFE5DDD3),
                  width: 1.0,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: 0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  cat,
                  style: TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF3D405B),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
