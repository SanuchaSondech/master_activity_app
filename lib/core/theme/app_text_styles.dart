import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// คลาสรวมสไตล์ตัวอักษรของแอปพลิเคชัน (Design Tokens - Typography)
/// รองรับภาษาไทยด้วยฟอนต์ Prompt และตัวเลขอ่านง่ายด้วย Outfit
abstract class AppTextStyles {
  // --- ฟอนต์ภาษาไทยและข้อความทั่วไป: Prompt ---

  /// หัวข้อขนาดใหญ่พิเศษ (เช่น หน้าหัวเรื่องหลัก, ตัวเลขเด่น) - ขนาด 28px
  static TextStyle displayLarge = GoogleFonts.prompt(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  /// หัวข้อขนาดใหญ่ (เช่น ชื่อหน้าจอ, หัวข้อส่วนสำคัญ) - ขนาด 22px
  static TextStyle headingLarge = GoogleFonts.prompt(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  /// หัวข้อขนาดกลาง (เช่น ชื่อการ์ด, หัวข้อย่อยในฟอร์ม) - ขนาด 18px
  static TextStyle headingMedium = GoogleFonts.prompt(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  /// เนื้อหาทั่วไปขนาดใหญ่ (Body Large) - ขนาด 16px
  static TextStyle bodyLarge = GoogleFonts.prompt(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  /// เนื้อหาทั่วไปขนาดมาตรฐาน (Body Medium) - ขนาด 14px
  static TextStyle bodyMedium = GoogleFonts.prompt(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  /// ตัวอักษรบนปุ่มกด (Button Label) - ขนาด 14px หนาปานกลาง
  static TextStyle labelButton = GoogleFonts.prompt(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    color: AppColors.textPrimary,
  );

  /// คำอธิบายย่อย / แคปชันใต้ภาพหรือฟิลด์ (Caption) - ขนาด 12px
  static TextStyle caption = GoogleFonts.prompt(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textSecondary,
  );

  // --- ฟอนต์ตัวเลขและภาษาอังกฤษ: Outfit ---

  /// ฟังก์ชันสร้างสไตล์ตัวอักษรภาษาอังกฤษหรือตัวเลขด้วยฟอนต์ Outfit
  static TextStyle outfit({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
    double? letterSpacing,
    Color color = AppColors.textPrimary,
  }) {
    return GoogleFonts.outfit(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }
}
