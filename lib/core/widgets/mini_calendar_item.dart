import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 📅 Component ปฏิทินจิ๋วส่วนกลาง (ใช้ร่วมกันได้ทุกหน้า)
class MiniCalendarItem extends StatelessWidget {
  final String calendarSvg; // 1. รูปแบบปฏิทิน (เช่น AppAssets.basic1Svg)
  final String? standSvg; // 2. ขาตั้งไม้ (เช่น AppAssets.wooden1Svg หรือ null)
  final String title; // 3. ชื่อหรือข้อความบนปฏิทิน
  final bool isSelected; // สถานะว่ากำลังเลือกอยู่หรือไม่
  final VoidCallback? onTap; // ฟังก์ชันเมื่อกดคลิก

  const MiniCalendarItem({
    super.key,
    required this.calendarSvg,
    this.standSvg,
    required this.title,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        // ถ้าถูกเลือกให้การ์ดลอยสูงขึ้น 6px
        transform: Matrix4.translationValues(0, isSelected ? -6 : 0, 0),
        child: SizedBox(
          width: 60,
          height: 75,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // 🪵 1. ขาตั้งไม้ (วางล่างสุด)
              if (standSvg != null)
                Positioned(
                  bottom: 0,
                  child: SvgPicture.asset(standSvg!, width: 39, height: 19),
                ),

              // 📅 2. ตัวปฏิทินจิ๋ว (วางซ้อนเหนือขาตั้ง)
              Positioned(
                bottom: 6,
                child: SizedBox(
                  width: 52,
                  height: 60,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SvgPicture.asset(calendarSvg, width: 52, height: 60),
                      Positioned(
                        bottom: 12,
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w600,
                            color: const Color(0xFF594A42),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 🌟 3. กรอบไฮไลท์สีส้มตอนเลือก
              if (isSelected)
                Positioned(
                  bottom: 4,
                  child: Container(
                    width: 54,
                    height: 62,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange, width: 2),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
