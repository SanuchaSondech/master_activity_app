import 'package:flutter/material.dart';

/// 🪵 แถบหัวข้อ Modal แก้ไขปฏิทิน (Cancel / Title / Save)
class EditCalendarHeader extends StatelessWidget {
  final VoidCallback onCancel;
  final VoidCallback onSave;

  const EditCalendarHeader({
    super.key,
    required this.onCancel,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton(
          onPressed: onCancel,
          child: const Text(
            'ยกเลิก',
            style: TextStyle(
              fontFamily: 'Prompt',
              fontSize: 15,
              color: Color(0xFF8D99AE),
            ),
          ),
        ),
        const Text(
          'ปรับแต่งปฏิทิน',
          style: TextStyle(
            fontFamily: 'Prompt',
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Color(0xFF3D405B),
          ),
        ),
        TextButton(
          onPressed: onSave,
          child: const Text(
            'บันทึก',
            style: TextStyle(
              fontFamily: 'Prompt',
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFFE07A5F),
            ),
          ),
        ),
      ],
    );
  }
}
