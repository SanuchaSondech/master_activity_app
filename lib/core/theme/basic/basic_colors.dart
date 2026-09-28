import 'package:flutter/material.dart';

/// 🎨 คลาสชุดสีพื้นฐานส่วนกลาง (Design Tokens - Basic / Core Palette)
/// จัดการสีที่เป็นโครงสร้างหลัก, พื้นผิว, เส้นขอบ, ตัวอักษร, สถาปัตยกรรม และสีสถานะ
/// ใช้ร่วมกันในทุกธีม (Shared Foundation across all Atmosphere Themes)
abstract class BasicColors {
  // --- 1. สีพื้นหลังและพื้นผิว (Background & Surfaces) ---
  /// สีพื้นหลังโหมดสว่าง (Off-White อบอุ่น สไตล์กระดาษ #FFFDF7)
  static const Color bgLight = Color(0xFFFFFDF7);

  /// สีพื้นหลังโหมดมืด (Dark Charcoal อุ่น ไม่ดำสนิท #1E1B18)
  static const Color bgDark = Color(0xFF1E1B18);

  /// สีพื้นผิวการ์ด/กล่องข้อความโหมดสว่าง (#FAF6EE)
  static const Color surfaceLight = Color(0xFFFAF6EE);

  /// สีพื้นผิวการ์ด/กล่องข้อความโหมดมืด (#2A2622)
  static const Color surfaceDark = Color(0xFF2A2622);

  /// สีกรอบเส้นขอบอุ่นนุ่มนวล (Muted Warm Border #E5DDD3)
  static const Color border = Color(0xFFE5DDD3);

  /// สีเส้นคั่นเนื้อหาอ่อนโยน (#F0ECE3)
  static const Color divider = Color(0xFFF0ECE3);

  // --- 2. สีตัวอักษรมาตรฐาน (Typography Colors) ---
  /// สีตัวอักษรหลัก (Deep Indigo Charcoal ชัดเจน อ่านง่าย #3D405B)
  static const Color textPrimary = Color(0xFF3D405B);

  /// สีตัวอักษรรอง / ข้อความคำอธิบายย่อย (Muted Grey-Blue #8D99AE)
  static const Color textSecondary = Color(0xFF8D99AE);

  /// สีข้อความคำใบ้ / Placeholder (#B0A8A0)
  static const Color textHint = Color(0xFFB0A8A0);

  /// สีตัวอักษรสถานะปิดใช้งาน / Disabled (#C7BEB5)
  static const Color textDisabled = Color(0xFFC7BEB5);

  /// สีตัวอักษรแบบจาง (#4A4E69)
  static const Color textMuted = Color(0xFF4A4E69);

  // --- 3. สีแบรนด์หลัก (Brand Palette Presets) ---
  /// ส้มดินเผาอบอุ่น Sunset Terracotta (#E07A5F)
  static const Color terracotta = Color(0xFFE07A5F);

  /// เขียวเสจทุ่งหญ้า Morning Meadow Sage (#81B29A)
  static const Color sage = Color(0xFF81B29A);

  /// ฟ้าครามสดใสยามเช้า Morning Sky Blue (#5B92E5)
  static const Color skyBlue = Color(0xFF5B92E5);

  /// สีหลักเริ่มต้น (Terracotta)
  static const Color primary = terracotta;

  /// สีรองเริ่มต้น (Sage)
  static const Color secondary = sage;

  // --- 4. ชุดสีสถาปัตยกรรมปราสาทนิทาน (Storybook Castle Architectural) ---
  /// สีโครงไม้เข้ม / เส้นขอบสเก็ตช์หลัก / ตัวอักษรสีไม้เข้ม (#4A3E37)
  static const Color woodDark = Color(0xFF4A3E37);

  /// สีไม้สักเข้ม / กรอบบานพับ / หมวกปล่องไฟ (#7D5333)
  static const Color woodFrame = Color(0xFF7D5333);

  /// สีไม้โอ๊คอบอุ่น / บัวชายคา / ขอบหน้าต่าง (#B88554)
  static const Color woodWarm = Color(0xFFB88554);

  /// สีไม้จางสำหรับข้อความที่ไม่ได้เลือก (#9C8573)
  static const Color woodMuted = Color(0xFF9C8573);

  /// สีวอลเปเปอร์ผนังครีมสว่างนวลตา (#FFFDF8)
  static const Color wallPaper = Color(0xFFFFFDF8);

  /// สีโลหะทองเหลือง / แสงสะท้อน / เปลวไฟโคม (#F4A261)
  static const Color brassGold = Color(0xFFF4A261);

  /// สีเนยอบอุ่น / แสงเรืองรองในห้องใต้หลังคา (#FFF1C5)
  static const Color butterToast = Color(0xFFFFF1C5);

  /// สีหินฐานราก (#8E7C6C)
  static const Color stoneBase = Color(0xFF8E7C6C);

  /// สีรอยต่อหินฐานราก (#6E5E50)
  static const Color stoneDark = Color(0xFF6E5E50);

  // --- 5. สีแสดงสถานะ (Semantic Status Colors) ---
  /// สีสถานะสำเร็จ / เสร็จสิ้น (เขียวอ่อน #81B29A)
  static const Color success = Color(0xFF81B29A);

  /// สีสถานะเตือน / รอการตรวจสอบ (เหลืองมัสตาร์ด #F2CC8F)
  static const Color warning = Color(0xFFF2CC8F);

  /// สีสถานะข้อผิดพลาด / ยกเลิก (แดง #D64545)
  static const Color error = Color(0xFFD64545);

  /// สีอันตราย / ลบข้อมูล (Danger #D64545)
  static const Color danger = error;

  /// สีแดงอ่อน / ไฮไลต์ข้อผิดพลาด (#E57373)
  static const Color errorLight = Color(0xFFE57373);

  /// สีวันหยุดพักผ่อน / วันอาทิตย์ (เทาอบอุ่น นุ่มนวล ไม่น่ากลัว #8A817C)
  static const Color holiday = Color(0xFF8A817C);

  /// สีพื้นหลังการ์ดวันหยุด (#F7F5F0)
  static const Color holidayBg = Color(0xFFF7F5F0);

  /// สีกรอบการ์ดวันหยุด (#E5DDD3)
  static const Color holidayBorder = Color(0xFFE5DDD3);

  // --- 6. สีปุ่มและการกระทำ (Button Action Colors) ---
  /// พื้นหลังปุ่มหลัก (Primary Button)
  static const Color buttonPrimary = terracotta;
  /// ตัวอักษรบนปุ่มหลัก (Primary Button Text)
  static const Color buttonPrimaryText = Colors.white;
  /// พื้นหลังปุ่มรอง (Secondary Button)
  static const Color buttonSecondary = surfaceLight;
  /// พื้นหลังปุ่มอันตราย (Danger Button)
  static const Color buttonDanger = error;

  // --- 6. สีการ์ดโพสต์อิทและสีตัวอักษรคู่กัน (Post-it Palette) ---
  /// สีโพสต์อิทสีเหลือง (#FFF3B0 / #FEF9C3)
  static const Color postitYellow = Color(0xFFFEF9C3);
  /// เส้นขอบโพสต์อิทสีเหลือง (#FDE047)
  static const Color postitYellowBorder = Color(0xFFFDE047);
  /// สีตัวอักษรบนโพสต์อิทสีเหลือง (#713F12)
  static const Color postitYellowText = Color(0xFF713F12);

  /// สีโพสต์อิทสีชมพู/พีช (#FFD6BA)
  static const Color postitPink = Color(0xFFFFD6BA);
  /// สีตัวอักษรบนโพสต์อิทสีชมพู/พีช (#592500)
  static const Color postitPinkText = Color(0xFF592500);

  /// สีโพสต์อิทสีเขียวมินต์ (#D8E2DC)
  static const Color postitGreen = Color(0xFFD8E2DC);
  /// สีตัวอักษรบนโพสต์อิทสีเขียวมินต์ (#1B4332)
  static const Color postitGreenText = Color(0xFF1B4332);

  /// สีโพสต์อิทสีฟ้าพาสเทล (#BEE1E6)
  static const Color postitBlue = Color(0xFFBEE1E6);
  /// สีตัวอักษรบนโพสต์อิทสีฟ้าพาสเทล (#1D3557)
  static const Color postitBlueText = Color(0xFF1D3557);

  /// สีโพสต์อิทสีม่วงลาเวนเดอร์ (#E0C3FC)
  static const Color postitPurple = Color(0xFFE0C3FC);
  /// สีตัวอักษรบนโพสต์อิทสีม่วงลาเวนเดอร์ (#4A126B)
  static const Color postitPurpleText = Color(0xFF4A126B);
}
