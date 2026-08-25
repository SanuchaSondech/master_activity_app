import 'package:flutter/material.dart';

/// 🏷️ ป้ายชื่อไม้ติดหน้าคานหิ้ง (Shelf Nameplate Plaque)
/// ถอดแบบดีไซน์มาจาก doc/prototype (shelf-nameplate-plate)
class ShelfNameplate extends StatelessWidget {
  final String title; // ข้อความชื่อปฏิทิน
  final bool isSelected; // สถานะว่าถูกเลือกอยู่หรือไม่
  final VoidCallback? onTap; // ฟังก์ชันเมื่อกดคลิก

  const ShelfNameplate({
    super.key,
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
        width: 72, // ขยายความกว้างป้ายให้รับข้อความได้สบายขึ้น
        height: 20,
        decoration: BoxDecoration(
          // สีไม้ธรรมชาติ (เมื่อเลือกจะเปลี่ยนเป็นสีทองอบอุ่น)
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isSelected
                ? const [Color(0xFFFFF1C5), Color(0xFFF6C878)] // Active Gold
                : const [Color(0xFFFBF8F2), Color(0xFFE5DDD3)], // Classic Wood
          ),
          borderRadius: BorderRadius.circular(6.5),
          border: Border.all(
            color: const Color(0xFF594A42),
            width: isSelected ? 2.0 : 1.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0xFF594A42),
              offset: Offset(0, 1.5),
              blurRadius: 0,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 🔩 น็อตหมุดซ้าย
            Positioned(
              left: 3.5,
              child: Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFEBE6DF),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF594A42),
                    width: 0.8,
                  ),
                ),
              ),
            ),

            // 🔩 น็อตหมุดขวา
            Positioned(
              right: 3.5,
              child: Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFEBE6DF),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF594A42),
                    width: 0.8,
                  ),
                ),
              ),
            ),

            // ✍️ ข้อความชื่อปฏิทิน (ใช้ FittedBox ย่อขนาดตัวอักษรให้อัตโนมัติ ไม่ตัดเป็น ...)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown, // ย่อตัวอักษรลงพอดีกรอบอัตโนมัติ
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 10,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isSelected
                          ? const Color(0xFF592500)
                          : const Color(0xFF3E2B1E),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
