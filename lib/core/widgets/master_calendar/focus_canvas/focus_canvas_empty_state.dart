import 'package:flutter/material.dart';

/// 📭 หน้าต้อนรับเมื่อกระดาน Focus ว่างเปล่า (Empty State)
class FocusCanvasEmptyState extends StatelessWidget {
  const FocusCanvasEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          margin: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5DDD3), width: 1),
            boxShadow: const [
              BoxShadow(
                color: Color(0x06000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 26,
                color: const Color(0xFFE07A5F).withValues(alpha: 0.8),
              ),
              const SizedBox(height: 4),
              const Text(
                'กระดานโฟกัสว่างเปล่า ✨',
                style: TextStyle(
                  fontFamily: 'Prompt',
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3D405B),
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'เลือกเครื่องเขียนจากถาดด้านล่างเพื่อตกแต่งกระดาน',
                style: TextStyle(
                  fontFamily: 'Prompt',
                  fontSize: 10.5,
                  color: Color(0xFF8D99AE),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
