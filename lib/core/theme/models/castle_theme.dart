import 'package:flutter/material.dart';

/// 🏰 Castle Atmosphere Theme Model
/// คลาสโมเดลบรรยากาศปราสาทและการ์ตูนมาสคอตสำหรับระบบ Castle Auth Animation
class CastleAtmosphereTheme {
  final String key;
  final String name;
  final Color primary;
  final Color dark;
  final Color canvas;
  final Color background;
  final Color accent;

  // Cat Mascot Tokens
  final String catBreed;
  final Color catFur;
  final Color catStripe;
  final Color catInnerEar;
  final Color catNose;
  final Color catEye;
  final Color catBlush;

  // Structural Colors
  final Color bgLight;
  final Color bgDark;
  final Color surfaceLight;
  final Color surfaceDark;
  final Color woodDark;
  final Color butterToast;

  const CastleAtmosphereTheme({
    required this.key,
    required this.name,
    required this.primary,
    required this.dark,
    required this.canvas,
    required this.background,
    required this.accent,
    required this.catBreed,
    required this.catFur,
    required this.catStripe,
    required this.catInnerEar,
    required this.catNose,
    required this.catEye,
    required this.catBlush,
    this.bgLight = const Color(0xFFF7F5F0),
    this.bgDark = const Color(0xFF1E1E24),
    this.surfaceLight = const Color(0xFFFFFFFF),
    this.surfaceDark = const Color(0xFF2B2D42),
    this.woodDark = const Color(0xFF4A3E3D),
    this.butterToast = const Color(0xFFFFF1C5),
  });

  /// 🟠 Terracotta Atmosphere (Login Mode - ส้มอิฐอบอุ่น)
  static const CastleAtmosphereTheme terracotta = CastleAtmosphereTheme(
    key: 'terracotta',
    name: 'Cozy Terracotta',
    primary: Color(0xFFE07A5F),
    dark: Color(0xFF9E4732),
    canvas: Color(0xFFFDFBF7),
    background: Color(0xFFF4EDE2),
    accent: Color(0xFFF2CC8F),
    catBreed: 'Calico',
    catFur: Color(0xFFF8F5F0),
    catStripe: Color(0xFFD48148),
    catInnerEar: Color(0xFFFFB5A7),
    catNose: Color(0xFFE07A5F),
    catEye: Color(0xFF4A3E3D),
    catBlush: Color(0xFFFFCAD4),
  );

  /// 🌿 Sage Atmosphere (Sign-Up Mode - เขียวเซจสงบ)
  static const CastleAtmosphereTheme sage = CastleAtmosphereTheme(
    key: 'sage',
    name: 'Serene Sage',
    primary: Color(0xFF81B29A),
    dark: Color(0xFF4E7763),
    canvas: Color(0xFFF8FAF8),
    background: Color(0xFFE8EFEA),
    accent: Color(0xFFE07A5F),
    catBreed: 'Russian Blue',
    catFur: Color(0xFF94A1B2),
    catStripe: Color(0xFF6C7A89),
    catInnerEar: Color(0xFFFFCAD4),
    catNose: Color(0xFF727C87),
    catEye: Color(0xFF81B29A),
    catBlush: Color(0xFFFFE5EC),
  );

  /// 🌊 Sky Blue Atmosphere (ท้องฟ้าแจ่มใส)
  static const CastleAtmosphereTheme skyBlue = CastleAtmosphereTheme(
    key: 'sky-blue',
    name: 'Morning Sky Blue',
    primary: Color(0xFF6BA4B8),
    dark: Color(0xFF3D6D7E),
    canvas: Color(0xFFF7FAFB),
    background: Color(0xFFE5EEF1),
    accent: Color(0xFFF2CC8F),
    catBreed: 'Siamese',
    catFur: Color(0xFFEDE8E1),
    catStripe: Color(0xFF8C7B6E),
    catInnerEar: Color(0xFFFFB5A7),
    catNose: Color(0xFF5A4D41),
    catEye: Color(0xFF4A90A4),
    catBlush: Color(0xFFFFCAD4),
  );

  static const List<CastleAtmosphereTheme> presets = [
    terracotta,
    sage,
    skyBlue,
  ];

  static CastleAtmosphereTheme fromKey(String? key) {
    if (key == null) return terracotta;
    return presets.firstWhere(
      (p) => p.key == key,
      orElse: () => terracotta,
    );
  }

  /// Dynamic Lerp สำหรับการเปลี่ยนโหมดแบบลื่นไหล
  static CastleAtmosphereTheme lerp(
    CastleAtmosphereTheme a,
    CastleAtmosphereTheme b,
    double t,
  ) {
    return CastleAtmosphereTheme(
      key: t < 0.5 ? a.key : b.key,
      name: t < 0.5 ? a.name : b.name,
      primary: Color.lerp(a.primary, b.primary, t) ?? a.primary,
      dark: Color.lerp(a.dark, b.dark, t) ?? a.dark,
      canvas: Color.lerp(a.canvas, b.canvas, t) ?? a.canvas,
      background: Color.lerp(a.background, b.background, t) ?? a.background,
      accent: Color.lerp(a.accent, b.accent, t) ?? a.accent,
      catBreed: t < 0.5 ? a.catBreed : b.catBreed,
      catFur: Color.lerp(a.catFur, b.catFur, t) ?? a.catFur,
      catStripe: Color.lerp(a.catStripe, b.catStripe, t) ?? a.catStripe,
      catInnerEar: Color.lerp(a.catInnerEar, b.catInnerEar, t) ?? a.catInnerEar,
      catNose: Color.lerp(a.catNose, b.catNose, t) ?? a.catNose,
      catEye: Color.lerp(a.catEye, b.catEye, t) ?? a.catEye,
      catBlush: Color.lerp(a.catBlush, b.catBlush, t) ?? a.catBlush,
      bgLight: Color.lerp(a.bgLight, b.bgLight, t) ?? a.bgLight,
      bgDark: Color.lerp(a.bgDark, b.bgDark, t) ?? a.bgDark,
      surfaceLight: Color.lerp(a.surfaceLight, b.surfaceLight, t) ?? a.surfaceLight,
      surfaceDark: Color.lerp(a.surfaceDark, b.surfaceDark, t) ?? a.surfaceDark,
      woodDark: Color.lerp(a.woodDark, b.woodDark, t) ?? a.woodDark,
      butterToast: Color.lerp(a.butterToast, b.butterToast, t) ?? a.butterToast,
    );
  }

  ThemeData toThemeData({bool isDark = false}) {
    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      primaryColor: primary,
      scaffoldBackgroundColor: isDark ? bgDark : bgLight,
      colorScheme: isDark
          ? ColorScheme.dark(
              primary: primary,
              secondary: accent,
              surface: surfaceDark,
            )
          : ColorScheme.light(
              primary: primary,
              secondary: accent,
              surface: surfaceLight,
            ),
    );
  }
}

// Backward compatibility alias
typedef AppAtmosphereTheme = CastleAtmosphereTheme;
typedef DynamicAtmosphereTheme = CastleAtmosphereTheme;
typedef TerracottaAtmosphereTheme = CastleAtmosphereTheme;
typedef SageAtmosphereTheme = CastleAtmosphereTheme;
typedef SkyBlueAtmosphereTheme = CastleAtmosphereTheme;
