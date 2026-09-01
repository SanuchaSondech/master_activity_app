import 'package:flutter/material.dart';

/// 📭 หน้าแสดงเมื่อไม่มีกิจกรรมในวันนั้น (Cozy Cats & Soup Responsive Empty State)
/// ปรับขนาดอัตโนมัติตามพื้นที่จริง (Adaptive Height) และป้องกันการล้นจอ (Zero Overflow)
class CalendarEventEmptyState extends StatelessWidget {
  final VoidCallback? onAddEvent;

  const CalendarEventEmptyState({
    super.key,
    this.onAddEvent,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isCompact = constraints.maxHeight < 160;

        return Container(
          width: double.infinity,
          height: constraints.maxHeight.isFinite ? constraints.maxHeight : null,
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: isCompact ? 10 : 16,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF6EE),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5DDD3), width: 1.2),
          ),
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 🐱 สัญลักษณ์อุ้งเท้าแมว / ไอคอนวันว่างแสนสบาย
                  Container(
                    width: isCompact ? 38 : 46,
                    height: isCompact ? 38 : 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFDF7),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFE5DDD3)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        '🐾',
                        style: TextStyle(fontSize: isCompact ? 18 : 22),
                      ),
                    ),
                  ),

                  SizedBox(height: isCompact ? 6 : 10),

                  // 📝 ข้อความหลัก
                  Text(
                    'ยังไม่มีกิจกรรมในวันนี้',
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: isCompact ? 13 : 14.5,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF3D405B),
                    ),
                  ),

                  const SizedBox(height: 2),

                  // 🌿 ข้อความรองอบอุ่น
                  Text(
                    'วันว่าง ๆ แสนสบาย หรือจะเริ่มจดบันทึกสิ่งใหม่ดีนะ ✨',
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: isCompact ? 10.5 : 11.5,
                      color: const Color(0xFF8D99AE),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: isCompact ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  if (onAddEvent != null && !isCompact) ...[
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: onAddEvent,
                      icon: const Icon(Icons.add_rounded, size: 15, color: Colors.white),
                      label: const Text(
                        'สร้างกิจกรรมใหม่',
                        style: TextStyle(
                          fontFamily: 'Prompt',
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE07A5F),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        minimumSize: const Size(0, 32),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
