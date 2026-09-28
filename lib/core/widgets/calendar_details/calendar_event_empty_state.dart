import 'package:flutter/material.dart';

/// 📭 หน้าแสดงเมื่อไม่มีกิจกรรมในวันนั้น (Cozy Clean Empty State)
/// ดีไซน์โปร่งโล่ง ไร้กล่องซ้อนกล่อง และไม่ใช้อิโมจิ AI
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

        return SizedBox(
          width: double.infinity,
          height: constraints.maxHeight.isFinite ? constraints.maxHeight : null,
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: isCompact ? 8 : 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 🐾 สัญลักษณ์อุ้งเท้าแมวแบบไอคอนมินิมอล ไม่ใช่อิโมจิ
                    Container(
                      width: isCompact ? 36 : 44,
                      height: isCompact ? 36 : 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE07A5F).withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.pets_rounded,
                          size: isCompact ? 18 : 22,
                          color: const Color(0xFFE07A5F),
                        ),
                      ),
                    ),

                    SizedBox(height: isCompact ? 6 : 10),

                    // ข้อความหลัก
                    Text(
                      'ยังไม่มีกิจกรรมในวันนี้',
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: isCompact ? 13 : 14.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF3D405B),
                      ),
                    ),

                    const SizedBox(height: 3),

                    // ข้อความรอง
                    Text(
                      'วันว่าง ๆ แสนสบาย หรือจะเริ่มจดบันทึกสิ่งใหม่ดีนะ',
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
                      const SizedBox(height: 12),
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
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                          minimumSize: const Size(0, 32),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
