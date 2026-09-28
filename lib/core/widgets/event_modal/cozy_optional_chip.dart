import 'package:flutter/material.dart';

/// 🏷️ ชิ้นส่วน Cozy Optional Action Chip แบบเลือกได้/ปิดได้
/// สกัดออกมาใช้ร่วมกันระหว่าง EventEditForm และ CreateTodoForm
class CozyOptionalChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color primaryColor;
  final VoidCallback onTap;

  const CozyOptionalChip({
    super.key,
    required this.label,
    required this.isActive,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? primaryColor.withValues(alpha: 0.12) : const Color(0xFFFAF6EE),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? primaryColor : const Color(0xFFE5DDD3),
            width: 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Prompt',
            fontSize: 10.5,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isActive ? primaryColor : const Color(0xFF8D99AE),
          ),
        ),
      ),
    );
  }
}
