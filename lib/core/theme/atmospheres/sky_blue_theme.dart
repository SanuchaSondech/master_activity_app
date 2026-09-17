import 'package:flutter/material.dart';
import '../base/app_atmosphere_theme.dart';
import '../basic/basic_colors.dart';

/// ☁️ Theme 3: Morning Sky Blue (โหมดท้องฟ้าสดใสยามเช้า - ธีม /sky-blue)
/// น้องแมวประจำธีม: แมววิเชียรมาศแต้มฟ้า (Blue Point Siamese)
class SkyBlueAtmosphereTheme extends AppAtmosphereTheme {
  const SkyBlueAtmosphereTheme();

  @override
  String get key => 'sky-blue';

  @override
  String get name => 'Morning Sky Blue';

  @override
  Color get primary => BasicColors.skyBlue; // #5B92E5

  @override
  Color get dark => const Color(0xFF3B6CB5);

  @override
  Color get canvas => const Color(0xFFF2F7FD);

  @override
  Color get background => const Color(0xFFDCE8F5);

  @override
  Color get accent => const Color(0xFF4A80D4);

  // 🐱 Cat Mascot
  @override
  String get catBreed => 'Blue Point Siamese (แมววิเชียรมาศแต้มฟ้า)';

  @override
  Color get catFur => const Color(0xFFFAF9F6); // ขนสีครีมขาวนุ่ม

  @override
  Color get catStripe => const Color(0xFF5D7B9A); // แต้มหู/หน้าผากสีฟ้าครามเทาหม่น

  @override
  Color get catInnerEar => const Color(0xFFFFD6E0); // ชมพูอ่อนพาสเทล

  @override
  Color get catNose => const Color(0xFFE58B98); // ชมพูกุหลาบ

  @override
  Color get catEye => const Color(0xFF1D65B2); // นัยน์ตาสีไพลินประกายฟ้าสดใส

  @override
  Color get catBlush => const Color(0x59FFB6C1); // แก้มชมพูเรื่อ
}

/// Instance สำหรับเรียกใช้งานโดยตรง
const SkyBlueAtmosphereTheme skyBlueAtmosphereTheme = SkyBlueAtmosphereTheme();
