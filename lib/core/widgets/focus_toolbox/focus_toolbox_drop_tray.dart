import 'package:flutter/material.dart';

/// 📥 ถาดเรืองแสงรับชิ้นส่วนสำหรับ Drag-to-Return (ลากลงมาลบ/เก็บคืนถาด)
class FocusToolboxDropTray extends StatelessWidget {
  final bool isActive;

  const FocusToolboxDropTray({
    super.key,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    if (!isActive) return const SizedBox.shrink();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 48,
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEEE),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE57373), width: 1.8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33E57373),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: const Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.archive_outlined, color: Color(0xFFD64545), size: 18),
            SizedBox(width: 6),
            Text(
              '📥 ปล่อยนิ้วที่นี่เพื่อเก็บคืนถาดเครื่องมือ',
              style: TextStyle(
                fontFamily: 'Prompt',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFFD64545),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
