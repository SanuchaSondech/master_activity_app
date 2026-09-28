import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../atmospheres/sage_theme.dart';
import '../atmospheres/sky_blue_theme.dart';
import '../atmospheres/terracotta_theme.dart';
import '../app_text_styles.dart';
import '../basic/basic_colors.dart';
import '../builtin/basic_dark_colors.dart';
import '../builtin/basic_light_colors.dart';
import 'app_theme_colors_extension.dart';

/// 🏰 คลาสแม่ของธีมบรรยากาศทั่วทั้งแอปพลิเคชัน (Base Abstract App Atmosphere Theme)
/// ใช้การสืบทอด (Inheritance) เพื่อบังคับให้ธีมใหม่ทุกธีมต้องประกาศตัวแปรสำคัญครบถ้วน 100%
/// และทำหน้าที่สร้าง ThemeData สำหรับคุมโทนสีทั้งระบบของแอปพลิเคชัน
abstract class AppAtmosphereTheme {
  const AppAtmosphereTheme();

  // =========================================================================
  // 1. พรีเซ็ตธีมหลัก (Static Presets & Registry)
  // =========================================================================
  /// 🌅 Theme 1: Sunset Terracotta (แมวส้ม Ginger Tabby)
  static const AppAtmosphereTheme terracotta = TerracottaAtmosphereTheme();

  /// 🌿 Theme 2: Morning Meadow Sage (แมวหมอก Silver Meadow Tabby)
  static const AppAtmosphereTheme sage = SageAtmosphereTheme();

  /// ☁️ Theme 3: Morning Sky Blue (แมววิเชียรมาศแต้มฟ้า Blue Point Siamese)
  static const AppAtmosphereTheme skyBlue = SkyBlueAtmosphereTheme();

  /// รายการธีมบรรยากาศทั้งหมดที่พร้อมใช้งานในระบบ
  static const List<AppAtmosphereTheme> presets = [
    terracotta,
    sage,
    skyBlue,
  ];

  /// ค้นหาธีมบรรยากาศตามรหัส (เช่น 'terracotta', 'sage', 'sky-blue')
  static AppAtmosphereTheme fromKey(String key) {
    return presets.firstWhere(
      (theme) => theme.key == key,
      orElse: () => terracotta,
    );
  }

  // =========================================================================
  // 2. ตัวแปรระบุเอกลักษณ์ของธีม (Theme Identity - บังคับระบุในคลาสลูก)
  // =========================================================================
  /// รหัสประจำธีมสำหรับเก็บค่าหรืออ้างอิง เช่น 'terracotta', 'sage', 'sky-blue'
  String get key;

  /// ชื่อภาษาไทย/อังกฤษของบรรยากาศ เช่น 'Sunset Terracotta', 'Morning Meadow Sage'
  String get name;

  // =========================================================================
  // 3. สีบรรยากาศหลักและสถาปัตยกรรม (Atmosphere Colors - บังคับระบุในคลาสลูก)
  // =========================================================================
  /// สีหลักของบรรยากาศ (กระเบื้องหลังคา, บานประตูไม้, ปุ่มหลัก, ไฮไลต์ฟอร์ม)
  Color get primary;

  /// สีเข้ม/เงาของบรรยากาศ (เส้นโครงกระเบื้องหลังคา, ขอบประตู)
  Color get dark;

  /// สีผืนผ้าใบ Canvas สำหรับพื้นผิวแคนวาสหรือกระดาษด้านนอก
  Color get canvas;

  /// สีพื้นหลังบรรยากาศ (สีขอบนอกสุดของหน้าต่างแอป)
  Color get background;

  /// สีเน้นเสริม (Accent)
  Color get accent;

  // =========================================================================
  // 4. โทนสีและสายพันธุ์น้องแมวประจำบรรยากาศ (Cat Mascot Tokens - บังคับระบุ)
  // =========================================================================
  /// ชื่อสายพันธุ์น้องแมวประจำธีม
  String get catBreed;

  /// สีขนหลักของน้องแมว
  Color get catFur;

  /// สีลวดลายคาดหน้าผากหรือแต้มสี
  Color get catStripe;

  /// สีด้านในใบหู
  Color get catInnerEar;

  /// สีจมูกสามเหลี่ยม
  Color get catNose;

  /// สีนัยน์ตาอะนิเมะ
  Color get catEye;

  /// สีแก้มยุ้ยอมชมพู
  Color get catBlush;

  // =========================================================================
  // 5. สีโครงสร้างส่วนกลาง (ดึงค่าเริ่มต้นจาก BasicColors หรือ Override ได้)
  // =========================================================================
  Color get bgLight => BasicColors.bgLight;
  Color get bgDark => BasicColors.bgDark;
  Color get surfaceLight => BasicColors.surfaceLight;
  Color get surfaceDark => BasicColors.surfaceDark;
  Color get border => BasicColors.border;
  Color get divider => BasicColors.divider;

  Color get textPrimary => BasicColors.textPrimary;
  Color get textSecondary => BasicColors.textSecondary;
  Color get textHint => BasicColors.textHint;
  Color get textMuted => BasicColors.textMuted;

  Color get woodDark => BasicColors.woodDark;
  Color get woodFrame => BasicColors.woodFrame;
  Color get woodWarm => BasicColors.woodWarm;
  Color get woodMuted => BasicColors.woodMuted;
  Color get wallPaper => BasicColors.wallPaper;
  Color get brassGold => BasicColors.brassGold;
  Color get butterToast => BasicColors.butterToast;
  Color get stoneBase => BasicColors.stoneBase;
  Color get stoneDark => BasicColors.stoneDark;

  Color get success => BasicColors.success;
  Color get warning => BasicColors.warning;
  Color get error => BasicColors.error;
  Color get errorLight => BasicColors.errorLight;

  // =========================================================================
  // 6. สร้าง Material 3 ThemeData สำหรับคุมโทนทั้งแอปพลิเคชัน (Global App Theme)
  // =========================================================================
  ThemeData toThemeData({bool isDark = false}) {
    if (isDark) {
      return ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bgDark,
        colorScheme: ColorScheme.dark(
          primary: primary,
          secondary: accent,
          surface: surfaceDark,
          error: error,
          onPrimary: Colors.white,
          onSurface: Colors.white,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: bgDark,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          ),
        ),
        textTheme: TextTheme(
          displayLarge: AppTextStyles.displayLarge.copyWith(color: Colors.white),
          titleLarge: AppTextStyles.headingLarge.copyWith(color: Colors.white),
          titleMedium: AppTextStyles.headingMedium.copyWith(color: Colors.white),
          bodyLarge: AppTextStyles.bodyLarge.copyWith(color: Colors.white),
          bodyMedium: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
          labelLarge: AppTextStyles.labelButton.copyWith(color: Colors.white),
          bodySmall: AppTextStyles.caption.copyWith(color: Colors.white60),
        ),
        extensions: const [
          AppThemeColorsExtension(BasicDarkColors()),
        ],
      );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: bgLight,
      colorScheme: ColorScheme.light(
        primary: primary,
        secondary: accent,
        surface: surfaceLight,
        error: error,
        onPrimary: Colors.white,
        onSurface: textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bgLight,
        foregroundColor: textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
      ),
      textTheme: TextTheme(
        displayLarge: AppTextStyles.displayLarge,
        titleLarge: AppTextStyles.headingLarge,
        titleMedium: AppTextStyles.headingMedium,
        bodyLarge: AppTextStyles.bodyLarge,
        bodyMedium: AppTextStyles.bodyMedium,
        labelLarge: AppTextStyles.labelButton,
        bodySmall: AppTextStyles.caption,
      ),
      extensions: const [
        AppThemeColorsExtension(BasicLightColors()),
      ],
    );
  }

  // =========================================================================
  // 7. Dynamic Lerp สำหรับอนิเมชันการเปลี่ยนธีมแบบลื่นไหล 60/120fps
  // =========================================================================
  static AppAtmosphereTheme lerp(
    AppAtmosphereTheme a,
    AppAtmosphereTheme b,
    double t,
  ) {
    return DynamicAtmosphereTheme(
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
    );
  }
}

/// คลาสรูปธรรมสำหรับเก็บค่าการผสมผสานสีระหว่างสองธีมแบบไดนามิก
class DynamicAtmosphereTheme extends AppAtmosphereTheme {
  @override
  final String key;
  @override
  final String name;
  @override
  final Color primary;
  @override
  final Color dark;
  @override
  final Color canvas;
  @override
  final Color background;
  @override
  final Color accent;
  @override
  final String catBreed;
  @override
  final Color catFur;
  @override
  final Color catStripe;
  @override
  final Color catInnerEar;
  @override
  final Color catNose;
  @override
  final Color catEye;
  @override
  final Color catBlush;

  const DynamicAtmosphereTheme({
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
  });
}
