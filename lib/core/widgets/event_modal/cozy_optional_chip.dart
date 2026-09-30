import 'package:flutter/material.dart';

import 'package:master_activity_app/core/theme/theme.dart';

/// 🏷️ ชิ้นส่วน Cozy Optional Action Chip แบบเลือกได้/ปิดได้
/// สกัดออกมาใช้ร่วมกันระหว่าง EventEditForm และ CreateTodoForm
class CozyOptionalChip extends StatelessWidget {
  final IconData? icon;
  final String label;
  final bool isActive;
  final Color primaryColor;
  final VoidCallback onTap;

  const CozyOptionalChip({
    super.key,
    this.icon,
    required this.label,
    required this.isActive,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? primaryColor.withValues(alpha: 0.12) : colors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? primaryColor : colors.border,
            width: 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 13,
                color: isActive ? primaryColor : colors.textSecondary,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Prompt',
                fontSize: 10.5,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                color: isActive ? primaryColor : colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}