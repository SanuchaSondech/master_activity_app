import 'package:flutter/material.dart';

/// คลาสรวมชุดสีทั้งหมดของแอปพลิเคชัน (Design Tokens - Colors)
/// แยกตามหมวดหมู่การใช้งานอย่างชัดเจน เพื่อให้เรียกใช้ได้ตรงกันทั้งโปรเจกต์
abstract class AppColors {
  // --- 1. สีพื้นหลังและพื้นผิว (Background & Surfaces) ---
  /// สีพื้นหลังโหมดสว่าง (Off-White อบอุ่น สไตล์กระดาษ)
  static const Color bgLight = Color(0xFFFFFDF7);

  /// สีพื้นหลังโหมดมืด (Dark Charcoal อุ่น ไม่ดำสนิท)
  static const Color bgDark = Color(0xFF1E1B18);

  /// สีพื้นผิวการ์ด/กล่องข้อความโหมดสว่าง
  static const Color surfaceLight = Color(0xFFFAF6EE);

  /// สีพื้นผิวการ์ด/กล่องข้อความโหมดมืด
  static const Color surfaceDark = Color(0xFF2A2622);

  /// สีกรอบเส้นขอบอุ่นนุ่มนวล (Muted Warm Border)
  static const Color border = Color(0xFFE5DDD3);

  // --- 2. สีหลักของแบรนด์และตัวอักษร (Brand Accents & Typography) ---
  /// สีหลัก (Terracotta Warm Orange)
  static const Color primary = Color(0xFFE07A5F);

  /// สีรอง (Sage Green เขียวละมุน)
  static const Color secondary = Color(0xFF81B29A);

  /// สีตัวอักษรหลัก (Deep Indigo Charcoal ชัดเจน อ่านง่าย)
  static const Color textPrimary = Color(0xFF3D405B);

  /// สีตัวอักษรรอง / ข้อความคำอธิบายย่อย (Muted Grey-Blue)
  static const Color textSecondary = Color(0xFF8D99AE);

  // --- 3. สีการ์ดโพสต์อิทและสีตัวอักษรคู่กัน (Post-it Palette) ---
  /// สีโพสต์อิทสีเหลือง (พาสเทล)
  static const Color postitYellow = Color(0xFFFFF3B0);
  /// สีตัวอักษรบนโพสต์อิทสีเหลือง (สีน้ำตาลเข้ม คอนทราสต์สูง)
  static const Color postitYellowText = Color(0xFF4A3E00);

  /// สีโพสต์อิทสีชมพู/พีช
  static const Color postitPink = Color(0xFFFFD6BA);
  /// สีตัวอักษรบนโพสต์อิทสีชมพู/พีช
  static const Color postitPinkText = Color(0xFF592500);

  /// สีโพสต์อิทสีเขียวมินต์
  static const Color postitGreen = Color(0xFFD8E2DC);
  /// สีตัวอักษรบนโพสต์อิทสีเขียวมินต์
  static const Color postitGreenText = Color(0xFF1B4332);

  /// สีโพสต์อิทสีฟ้าพาสเทล
  static const Color postitBlue = Color(0xFFBEE1E6);
  /// สีตัวอักษรบนโพสต์อิทสีฟ้าพาสเทล
  static const Color postitBlueText = Color(0xFF1D3557);

  /// สีโพสต์อิทสีม่วงลาเวนเดอร์
  static const Color postitPurple = Color(0xFFE0C3FC);
  /// สีตัวอักษรบนโพสต์อิทสีม่วงลาเวนเดอร์
  static const Color postitPurpleText = Color(0xFF4A126B);

  // --- 4. สีแสดงสถานะ (Semantic Status Colors) ---
  /// สีสถานะสำเร็จ / เสร็จสิ้น (เขียวอ่อน)
  static const Color success = Color(0xFF81B29A);

  /// สีสถานะเตือน / รอการตรวจสอบ (เหลืองมัสตาร์ด)
  static const Color warning = Color(0xFFF2CC8F);

  /// สีสถานะข้อผิดพลาด / ยกเลิก (แดง)
  static const Color error = Color(0xFFE63946);
}
