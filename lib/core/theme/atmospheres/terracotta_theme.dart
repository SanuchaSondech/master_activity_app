import 'package:flutter/material.dart';
import '../base/app_atmosphere_theme.dart';
import '../basic/basic_colors.dart';

/// 🌅 Theme 1: Sunset Terracotta (โหมดเข้าสู่ระบบ - ส้มดินเผาแสนอบอุ่น)
/// น้องแมวประจำธีม: แมวส้มชีสอบอุ่น (Ginger Cheese Tabby)
class TerracottaAtmosphereTheme extends AppAtmosphereTheme {
  const TerracottaAtmosphereTheme();

  @override
  String get key => 'terracotta';

  @override
  String get name => 'Sunset Terracotta';

  @override
  Color get primary => BasicColors.terracotta; // #E07A5F

  @override
  Color get dark => const Color(0xFFB3583F);

  @override
  Color get canvas => const Color(0xFFFAF6EE);

  @override
  Color get background => const Color(0xFFE8DCCB);

  @override
  Color get accent => const Color(0xFFD97736);

  // 🐱 Cat Mascot
  @override
  String get catBreed => 'Ginger Tabby (แมวส้ม)';

  @override
  Color get catFur => const Color(0xFFF7A55C); // ส้มฮันนี่ขิงอบอุ่น

  @override
  Color get catStripe => const Color(0xFFD6732B); // น้ำตาลคาราเมลทอง

  @override
  Color get catInnerEar => const Color(0xFFFFC5B8); // ชมพูพีชอ่อน

  @override
  Color get catNose => const Color(0xFFE27357); // ชมพูดินเผา

  @override
  Color get catEye => const Color(0xFF382922); // น้ำตาลช็อกโกแลตประกายทอง

  @override
  Color get catBlush => const Color(0x59FFA07A); // พีชคอรัลเรื่อ ๆ
}
