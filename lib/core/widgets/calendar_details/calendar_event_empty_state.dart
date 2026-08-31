import 'package:flutter/material.dart';

/// 📭 หน้าแสดงเมื่อไม่มีกิจกรรมในวันนั้น (Empty State)
class CalendarEventEmptyState extends StatelessWidget {
  const CalendarEventEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_available_rounded,
            size: 38,
            color: const Color(0xFF8D99AE).withValues(alpha: 0.4),
          ),
          const SizedBox(height: 6),
          const Text(
            'ไม่มีกิจกรรมสำหรับวันนี้',
            style: TextStyle(
              fontFamily: 'Prompt',
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF8D99AE),
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'แตะปุ่ม "+ เพิ่ม" เพื่อสร้างกิจกรรมใหม่',
            style: TextStyle(
              fontFamily: 'Prompt',
              fontSize: 11,
              color: Color(0xFFB0A8A0),
            ),
          ),
        ],
      ),
    );
  }
}
