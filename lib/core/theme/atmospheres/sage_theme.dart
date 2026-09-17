import 'package:flutter/material.dart';
import '../base/app_atmosphere_theme.dart';

/// 🌿 Theme 2: Morning Meadow Sage (โหมดสมัครสมาชิกใหม่ - ทุ่งหญ้าเสจยามเช้า)
/// น้องแมวประจำธีม: แมวหมอกทุ่งหญ้าครีมเงิน (Silver Meadow & Cream Tabby)
class SageAtmosphereTheme extends AppAtmosphereTheme {
  const SageAtmosphereTheme();

  @override
  String get key => 'sage';

  @override
  String get name => 'Morning Meadow Sage';

  @override
  Color get primary => const Color(0xFF6E9A82);

  @override
  Color get dark => const Color(0xFF4F7561);

  @override
  Color get canvas => const Color(0xFFEDF4F0);

  @override
  Color get background => const Color(0xFFDDE7E1);

  @override
  Color get accent => const Color(0xFF436B55);

  // 🐱 Cat Mascot
  @override
  String get catBreed => 'Silver Meadow Tabby (แมวหมอกสีครีม)';

  @override
  Color get catFur => const Color(0xFFEAE5DE); // ครีมนมหมอกเงินละมุนตา

  @override
  Color get catStripe => const Color(0xFF6E8E7D); // ลายเสจเขียวทุ่งหญ้าป่าสน

  @override
  Color get catInnerEar => const Color(0xFFFFD1DC); // ชมพูกลีบซากุระอ่อน

  @override
  Color get catNose => const Color(0xFFDE7C88); // ชมพูกุหลาบสดใส

  @override
  Color get catEye => const Color(0xFF2A3D32); // เขียวมรกตไพรลึก

  @override
  Color get catBlush => const Color(0x59FFAEC9); // ชมพูดอกไม้ยามเช้า
}
