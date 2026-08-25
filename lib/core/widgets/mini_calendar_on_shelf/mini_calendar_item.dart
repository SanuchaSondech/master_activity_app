import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../models/calendar_style.dart';

/// 📅 Component ปฏิทินจิ๋วส่วนกลาง (ใช้ร่วมกันได้ทุกหน้า)
class MiniCalendarItem extends StatelessWidget {
  final CalendarStyle style; // 1. โมเดลรูปแบบปฏิทิน (เช่น CalendarStyle.basic1)
  final Color?
  headerColor; // 2. สีแถบด้านบนแบบกำหนดเอง (ถ้าเป็น null จะใช้สีเริ่มต้นของสไตล์นั้น)
  final String?
  customStandSvg; // 3. ขาตั้งไม้แบบกำหนดเอง (ถ้าไม่ใส่จะใช้ขาตั้งเริ่มต้นของสไตล์)
  final bool isSelected; // สถานะว่ากำลังเลือกอยู่หรือไม่
  final VoidCallback? onTap; // ฟังก์ชันเมื่อกดคลิก

  const MiniCalendarItem({
    super.key,
    required this.style,
    this.headerColor,
    this.customStandSvg,
    this.isSelected = false,
    this.onTap,
  });

  // แปลง Color ของ Flutter เป็นรหัส Hex Code (เช่น #90CAF9)
  String _toHex(Color color) {
    final hex = color.toARGB32().toRadixString(16).padLeft(8, '0');
    return '#${hex.substring(2)}';
  }

  // 🚀 โหลดไฟล์ SVG และเปลี่ยนสีแถบอัตโนมัติ (Generic สำหรับทุกแบบ ไม่ต้องมี if/else)
  Widget _buildCalendarSvg() {
    if (headerColor == null) {
      // กรณีใช้สีดั้งเดิม: โหลดไฟล์ SVG ตรง ๆ รวดเร็วทันใจ
      return SvgPicture.asset(style.svgAsset, width: 52, height: 60);
    }

    // กรณีเปลี่ยนสี: อ่านไฟล์ SVG มาและแทนที่ defaultHeaderHex เป็นสีใหม่
    return FutureBuilder<String>(
      future: rootBundle.loadString(style.svgAsset),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(width: 52, height: 60);
        }
        final newHex = _toHex(headerColor!);
        final updatedSvg = snapshot.data!.replaceAll(
          style.defaultHeaderHex,
          newHex,
        );
        return SvgPicture.string(updatedSvg, width: 52, height: 60);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final stand = customStandSvg ?? style.defaultStand;

    // 🌟 สภาวะปกติลดขนาดลง 15% (0.85) | เมื่อถูกเลือกขยายใหญ่ขึ้น 1.15 เท่าจากปกติ (0.85 * 1.15 = ~0.98)
    final double scale = isSelected ? (0.85 * 1.15) : 0.85;

    return GestureDetector(
      onTap: onTap,
      // 🚀 ใช้ AnimatedScale ขยายขนาดอย่างนุ่มนวล โดยอิงฐานล่างเป็นจุดหมุน (ก้นปฏิทินไม่ลอยหลุดคาน)
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutBack, // อนิเมชันเด้งขยายตัวอย่างเป็นธรรมชาติ
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: 60,
          height: 75,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // 🪵 1. ขาตั้งไม้ (วางล่างสุด)
              if (stand != null)
                Positioned(
                  bottom: 0,
                  child: SvgPicture.asset(stand, width: 39, height: 19),
                ),

              // 📅 2. ตัวปฏิทินจิ๋ว (วางซ้อนเหนือขาตั้ง)
              Positioned(
                bottom: 6,
                child: SizedBox(
                  width: 52,
                  height: 60,
                  child: _buildCalendarSvg(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
