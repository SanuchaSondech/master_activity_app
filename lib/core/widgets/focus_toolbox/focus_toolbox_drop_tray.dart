import 'package:flutter/material.dart';

/// 🗑️ แถบถังขยะ / ถาดเรืองแสงสำหรับลบและเก็บคืนชิ้นส่วน (Trash Drop Bar)
/// แสดงผลเต็มพื้นที่ของถาดเครื่องมือทันทีที่มีการกดค้างลากชิ้นส่วน (Drag to Delete)
class FocusToolboxDropTray extends StatelessWidget {
  final bool isHovered;

  const FocusToolboxDropTray({super.key, required this.isHovered});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: double.infinity,
      decoration: BoxDecoration(
        color: isHovered ? const Color(0xFFFFDADA) : const Color(0xFFFFF0F0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isHovered ? const Color(0xFFE53935) : const Color(0xFFE57373),
          width: isHovered ? 2.2 : 1.5,
        ),
        boxShadow: [
          if (isHovered)
            const BoxShadow(
              color: Color(0x33E53935),
              blurRadius: 12,
              spreadRadius: 2,
            ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: isHovered ? 1.25 : 1.0,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutBack,
              child: Icon(
                isHovered
                    ? Icons.delete_forever_rounded
                    : Icons.delete_outline_rounded,
                size: 38,
                color: isHovered
                    ? const Color(0xFFD32F2F)
                    : const Color(0xFFE57373),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isHovered
                  ? 'ปล่อยนิ้วเพื่อลบชิ้นส่วนนี้'
                  : 'ลากลงมาที่นี่เพื่อลบ',
              style: TextStyle(
                fontFamily: 'Prompt',
                fontSize: isHovered ? 14 : 13,
                fontWeight: FontWeight.bold,
                color: isHovered
                    ? const Color(0xFFD32F2F)
                    : const Color(0xFFE57373),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
