import 'package:flutter/material.dart';
import '../../models/calendar_style.dart';
import '../mini_calendar_on_shelf/mini_calendar_on_shelf.dart';

/// 🖼️ Live Interactive Preview สำหรับดูผลลัพธ์ปฏิทินจิ๋วบนหิ้งไม้
class EditCalendarPreview extends StatelessWidget {
  final CalendarStyle style;
  final Color headerColor;
  final String title;

  const EditCalendarPreview({
    super.key,
    required this.style,
    required this.headerColor,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF6EE),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5DDD3), width: 1),
        ),
        child: Column(
          children: [
            SizedBox(
              height: 90,
              child: MiniCalendarItem(
                style: style,
                headerColor: headerColor,
                isSelected: true,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title.isEmpty ? 'ตัวอย่างชื่อปฏิทิน' : title,
              style: const TextStyle(
                fontFamily: 'Prompt',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF3D405B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
