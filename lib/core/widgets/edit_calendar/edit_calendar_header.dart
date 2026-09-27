import 'package:flutter/material.dart';

/// 🪵 แถบหัวข้อ Modal แก้ไข/สร้างปฏิทิน (Close X / Title / Delete or Close X)
class EditCalendarHeader extends StatelessWidget {
  final String title;
  final VoidCallback onClose;
  final VoidCallback? onDelete; // ถ้ามี (Edit Mode) จะแสดงไอคอนถังขยะสีแดงทางขวา

  const EditCalendarHeader({
    super.key,
    required this.title,
    required this.onClose,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final bool isEditMode = onDelete != null;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (isEditMode)
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, size: 22, color: Color(0xFF8D99AE)),
            tooltip: 'ปิด',
            splashRadius: 20,
          )
        else
          const SizedBox(width: 48), // ให้ Title อยู่ตรงกลางอย่างสมดุล

        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Prompt',
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Color(0xFF3D405B),
          ),
        ),

        if (isEditMode)
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded, size: 22, color: Color(0xFFE76F51)),
            tooltip: 'ลบปฏิทิน',
            splashRadius: 20,
          )
        else
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, size: 22, color: Color(0xFF8D99AE)),
            tooltip: 'ปิด',
            splashRadius: 20,
          ),
      ],
    );
  }
}
