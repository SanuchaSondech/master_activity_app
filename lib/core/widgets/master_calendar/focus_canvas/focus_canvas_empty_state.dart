import 'package:flutter/material.dart';

/// 📭 หน้าต้อนรับเมื่อกระดาน Focus ว่างเปล่า (Empty State)
class FocusCanvasEmptyState extends StatelessWidget {
  const FocusCanvasEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: IgnorePointer(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.draw_outlined,
              size: 32,
              color: Color(0xFFC4BBB0),
            ),
            SizedBox(height: 8),
            Text(
              'กระดานโฟกัสว่างเปล่า',
              style: TextStyle(
                fontFamily: 'Prompt',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF7A756D),
              ),
            ),
            SizedBox(height: 4),
            Text(
              'เลือกเครื่องเขียนจากถาดด้านล่างเพื่อตกแต่งกระดาน',
              style: TextStyle(
                fontFamily: 'Prompt',
                fontSize: 11,
                color: Color(0xFFA69F94),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
