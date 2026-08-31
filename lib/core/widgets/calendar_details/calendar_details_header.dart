import 'package:flutter/material.dart';

/// 📌 แถบหัวข้อวันที่ + ปุ่มเพิ่มกิจกรรม สำหรับส่วนล่าง (Details Header)
class CalendarDetailsHeader extends StatelessWidget {
  final String formattedDate;
  final bool isToday;
  final VoidCallback? onAddEvent;

  const CalendarDetailsHeader({
    super.key,
    required this.formattedDate,
    required this.isToday,
    this.onAddEvent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      isToday ? 'วันนี้ 📌' : 'กิจกรรมประจำวัน 🗓️',
                      style: const TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3D405B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isToday) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE07A5F).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Today',
                        style: TextStyle(
                          fontFamily: 'Prompt',
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE07A5F),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 1),
              Text(
                formattedDate,
                style: const TextStyle(
                  fontFamily: 'Prompt',
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF8D99AE),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),

        // ➕ ปุ่มเพิ่มกิจกรรม
        ElevatedButton.icon(
          onPressed: onAddEvent ?? () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  'เปิดฟอร์มเพิ่มกิจกรรมใหม่ (UI Demo)',
                  style: TextStyle(fontFamily: 'Prompt', fontSize: 13),
                ),
                behavior: SnackBarBehavior.floating,
                backgroundColor: const Color(0xFFE07A5F),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE07A5F),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            minimumSize: const Size(0, 32),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            elevation: 0,
          ),
          icon: const Icon(Icons.add_rounded, size: 16),
          label: const Text(
            'เพิ่ม',
            style: TextStyle(
              fontFamily: 'Prompt',
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
