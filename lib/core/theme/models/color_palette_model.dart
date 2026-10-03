import 'package:flutter/material.dart';
import '../../utils/color_utils.dart';
import 'app_theme_colors.dart';
import 'unlock_type.dart';

/// 🎨 โทเค็นสีที่สร้างขึ้นสำหรับแต่ละโหมด (Light/Dark Tokens)
class PaletteTokens implements AppThemeColors {
  @override final Color background;
  @override final Color surface;
  @override final Color surfaceVariant;
  @override final Color border;
  @override final Color divider;

  @override final Color textPrimary;
  @override final Color textSecondary;
  @override final Color textHint;
  @override final Color textDisabled;
  @override final Color textMuted;

  @override final Color primary;
  @override final Color primaryDark;
  @override final Color secondary;
  @override final Color accent;

  @override final Color woodDark;
  @override final Color woodFrame;
  @override final Color woodWarm;
  @override final Color woodMuted;
  @override final Color wallPaper;
  @override final Color brassGold;
  @override final Color butterToast;
  @override final Color stoneBase;
  @override final Color stoneDark;

  @override final Color success;
  @override final Color warning;
  @override final Color error;
  @override final Color errorLight;
  @override final Color danger;
  @override final Color holiday;
  @override final Color holidayBg;
  @override final Color holidayBorder;

  @override final Color buttonPrimary;
  @override final Color buttonPrimaryText;
  @override final Color buttonSecondary;
  @override final Color buttonDanger;

  @override final Color postitYellow;
  @override final Color postitYellowBorder;
  @override final Color postitYellowText;
  @override final Color postitPink;
  @override final Color postitPinkText;
  @override final Color postitGreen;
  @override final Color postitGreenText;
  @override final Color postitBlue;
  @override final Color postitBlueText;
  @override final Color postitPurple;
  @override final Color postitPurpleText;

  // 🏰 Castle Atmosphere & Auth Tokens
  @override final Color castleRoof;
  @override final Color castleRoofDark;
  @override final Color castleCanvas;
  @override final Color authBackground;
  @override final Color authBackgroundSage;
  @override final Color castleRoofSage;
  @override final Color castleRoofSageDark;

  // 🐱 Cat Mascot Tokens (Calico / Terracotta Mode)
  @override final Color catFur;
  @override final Color catStripe;
  @override final Color catInnerEar;
  @override final Color catNose;
  @override final Color catEye;
  @override final Color catBlush;

  // 🐱 Cat Mascot Tokens (Russian Blue / Sage Mode)
  @override final Color catFurSage;
  @override final Color catStripeSage;
  @override final Color catInnerEarSage;
  @override final Color catNoseSage;
  @override final Color catEyeSage;
  @override final Color catBlushSage;

  // 🏡 Attic Window & Chimney Tokens
  @override final Color windowFrameIvory;
  @override final Color windowGlowInner;
  @override final Color windowGlowOuter;
  @override final Color catPawBeans;
  @override final Color chimneyBrick;
  @override final Color chimneyCap;

  // 🌲 Cottage Timber, Ivy & Door Tokens
  @override final Color timberLight;
  @override final Color timberDark;
  @override final Color ivyStem;
  @override final Color ivyLeaf;
  @override final Color doorPlanks;
  @override final Color inputFocusFill;

  // 🪵 Rustic Log Title Outline & Shadow Tokens
  @override final Color logTitleOutline;
  @override final Color logTitleShadow;

  const PaletteTokens({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.border,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.textDisabled,
    required this.textMuted,
    required this.primary,
    required this.primaryDark,
    required this.secondary,
    required this.accent,
    required this.woodDark,
    required this.woodFrame,
    required this.woodWarm,
    required this.woodMuted,
    required this.wallPaper,
    required this.brassGold,
    required this.butterToast,
    required this.stoneBase,
    required this.stoneDark,
    required this.success,
    required this.warning,
    required this.error,
    required this.errorLight,
    required this.danger,
    required this.holiday,
    required this.holidayBg,
    required this.holidayBorder,
    required this.buttonPrimary,
    required this.buttonPrimaryText,
    required this.buttonSecondary,
    required this.buttonDanger,
    required this.postitYellow,
    required this.postitYellowBorder,
    required this.postitYellowText,
    required this.postitPink,
    required this.postitPinkText,
    required this.postitGreen,
    required this.postitGreenText,
    required this.postitBlue,
    required this.postitBlueText,
    required this.postitPurple,
    required this.postitPurpleText,
    required this.castleRoof,
    required this.castleRoofDark,
    required this.castleCanvas,
    required this.authBackground,
    required this.authBackgroundSage,
    required this.castleRoofSage,
    required this.castleRoofSageDark,
    required this.catFur,
    required this.catStripe,
    required this.catInnerEar,
    required this.catNose,
    required this.catEye,
    required this.catBlush,
    required this.catFurSage,
    required this.catStripeSage,
    required this.catInnerEarSage,
    required this.catNoseSage,
    required this.catEyeSage,
    required this.catBlushSage,
    required this.windowFrameIvory,
    required this.windowGlowInner,
    required this.windowGlowOuter,
    required this.catPawBeans,
    required this.chimneyBrick,
    required this.chimneyCap,
    required this.timberLight,
    required this.timberDark,
    required this.ivyStem,
    required this.ivyLeaf,
    required this.doorPlanks,
    required this.inputFocusFill,
    required this.logTitleOutline,
    required this.logTitleShadow,
  });

  factory PaletteTokens.fromMap(Map<String, dynamic> m, {PaletteTokens? fallback}) {
    Color c(dynamic val, Color fb) => ColorUtils.parse(val, fallback: fb);

    return PaletteTokens(
      background: c(m['background'], fallback?.background ?? const Color(0xFFFFFDF7)),
      surface: c(m['surface'], fallback?.surface ?? const Color(0xFFFAF6EE)),
      surfaceVariant: c(m['surfaceVariant'], fallback?.surfaceVariant ?? const Color(0xFFF5EFE6)),
      border: c(m['border'], fallback?.border ?? const Color(0xFFE5DDD3)),
      divider: c(m['divider'], fallback?.divider ?? const Color(0xFFF0ECE3)),

      textPrimary: c(m['textPrimary'], fallback?.textPrimary ?? const Color(0xFF3D405B)),
      textSecondary: c(m['textSecondary'], fallback?.textSecondary ?? const Color(0xFF8D99AE)),
      textHint: c(m['textHint'], fallback?.textHint ?? const Color(0xFFB0A8A0)),
      textDisabled: c(m['textDisabled'], fallback?.textDisabled ?? const Color(0xFFC7BEB5)),
      textMuted: c(m['textMuted'], fallback?.textMuted ?? const Color(0xFF4A4E69)),

      primary: c(m['primary'], fallback?.primary ?? const Color(0xFFE07A5F)),
      primaryDark: c(m['primaryDark'], fallback?.primaryDark ?? const Color(0xFFB3583F)),
      secondary: c(m['secondary'], fallback?.secondary ?? const Color(0xFF81B29A)),
      accent: c(m['accent'], fallback?.accent ?? const Color(0xFFD97736)),

      woodDark: c(m['woodDark'], fallback?.woodDark ?? const Color(0xFF4A3E37)),
      woodFrame: c(m['woodFrame'], fallback?.woodFrame ?? const Color(0xFF7D5333)),
      woodWarm: c(m['woodWarm'], fallback?.woodWarm ?? const Color(0xFFB88554)),
      woodMuted: c(m['woodMuted'], fallback?.woodMuted ?? const Color(0xFF9C8573)),
      wallPaper: c(m['wallPaper'], fallback?.wallPaper ?? const Color(0xFFFFFDF8)),
      brassGold: c(m['brassGold'], fallback?.brassGold ?? const Color(0xFFF4A261)),
      butterToast: c(m['butterToast'], fallback?.butterToast ?? const Color(0xFFFFF1C5)),
      stoneBase: c(m['stoneBase'], fallback?.stoneBase ?? const Color(0xFF8E7C6C)),
      stoneDark: c(m['stoneDark'], fallback?.stoneDark ?? const Color(0xFF6E5E50)),

      success: c(m['success'], fallback?.success ?? const Color(0xFF81B29A)),
      warning: c(m['warning'], fallback?.warning ?? const Color(0xFFF2CC8F)),
      error: c(m['error'], fallback?.error ?? const Color(0xFFD64545)),
      errorLight: c(m['errorLight'], fallback?.errorLight ?? const Color(0xFFE57373)),
      danger: c(m['danger'], fallback?.danger ?? const Color(0xFFD64545)),
      holiday: c(m['holiday'], fallback?.holiday ?? const Color(0xFF8A817C)),
      holidayBg: c(m['holidayBg'], fallback?.holidayBg ?? const Color(0xFFF7F5F0)),
      holidayBorder: c(m['holidayBorder'], fallback?.holidayBorder ?? const Color(0xFFE5DDD3)),

      buttonPrimary: c(m['buttonPrimary'], fallback?.buttonPrimary ?? const Color(0xFFE07A5F)),
      buttonPrimaryText: c(m['buttonPrimaryText'], fallback?.buttonPrimaryText ?? Colors.white),
      buttonSecondary: c(m['buttonSecondary'], fallback?.buttonSecondary ?? const Color(0xFFFAF6EE)),
      buttonDanger: c(m['buttonDanger'], fallback?.buttonDanger ?? const Color(0xFFD64545)),

      postitYellow: c(m['postitYellow'], fallback?.postitYellow ?? const Color(0xFFFEF9C3)),
      postitYellowBorder: c(m['postitYellowBorder'], fallback?.postitYellowBorder ?? const Color(0xFFFDE047)),
      postitYellowText: c(m['postitYellowText'], fallback?.postitYellowText ?? const Color(0xFF713F12)),
      postitPink: c(m['postitPink'], fallback?.postitPink ?? const Color(0xFFFFD6BA)),
      postitPinkText: c(m['postitPinkText'], fallback?.postitPinkText ?? const Color(0xFF592500)),
      postitGreen: c(m['postitGreen'], fallback?.postitGreen ?? const Color(0xFFD8E2DC)),
      postitGreenText: c(m['postitGreenText'], fallback?.postitGreenText ?? const Color(0xFF1B4332)),
      postitBlue: c(m['postitBlue'], fallback?.postitBlue ?? const Color(0xFFBEE1E6)),
      postitBlueText: c(m['postitBlueText'], fallback?.postitBlueText ?? const Color(0xFF1D3557)),
      postitPurple: c(m['postitPurple'], fallback?.postitPurple ?? const Color(0xFFE0C3FC)),
      postitPurpleText: c(m['postitPurpleText'], fallback?.postitPurpleText ?? const Color(0xFF4A126B)),

      castleRoof: c(m['castleRoof'], fallback?.castleRoof ?? const Color(0xFFE07A5F)),
      castleRoofDark: c(m['castleRoofDark'], fallback?.castleRoofDark ?? const Color(0xFF9E4732)),
      castleCanvas: c(m['castleCanvas'], fallback?.castleCanvas ?? const Color(0xFFFDFBF7)),
      authBackground: c(m['authBackground'], fallback?.authBackground ?? const Color(0xFFF4EDE2)),
      authBackgroundSage: c(m['authBackgroundSage'], fallback?.authBackgroundSage ?? const Color(0xFFE8EFEA)),
      castleRoofSage: c(m['castleRoofSage'], fallback?.castleRoofSage ?? const Color(0xFF81B29A)),
      castleRoofSageDark: c(m['castleRoofSageDark'], fallback?.castleRoofSageDark ?? const Color(0xFF4E7763)),

      catFur: c(m['catFur'], fallback?.catFur ?? const Color(0xFFF8F5F0)),
      catStripe: c(m['catStripe'], fallback?.catStripe ?? const Color(0xFFD48148)),
      catInnerEar: c(m['catInnerEar'], fallback?.catInnerEar ?? const Color(0xFFFFB5A7)),
      catNose: c(m['catNose'], fallback?.catNose ?? const Color(0xFFE07A5F)),
      catEye: c(m['catEye'], fallback?.catEye ?? const Color(0xFF4A3E3D)),
      catBlush: c(m['catBlush'], fallback?.catBlush ?? const Color(0xFFFFCAD4)),

      catFurSage: c(m['catFurSage'], fallback?.catFurSage ?? const Color(0xFF94A1B2)),
      catStripeSage: c(m['catStripeSage'], fallback?.catStripeSage ?? const Color(0xFF6C7A89)),
      catInnerEarSage: c(m['catInnerEarSage'], fallback?.catInnerEarSage ?? const Color(0xFFFFCAD4)),
      catNoseSage: c(m['catNoseSage'], fallback?.catNoseSage ?? const Color(0xFF727C87)),
      catEyeSage: c(m['catEyeSage'], fallback?.catEyeSage ?? const Color(0xFF81B29A)),
      catBlushSage: c(m['catBlushSage'], fallback?.catBlushSage ?? const Color(0xFFFFE5EC)),

      windowFrameIvory: c(m['windowFrameIvory'], fallback?.windowFrameIvory ?? const Color(0xFFFFFDF0)),
      windowGlowInner: c(m['windowGlowInner'], fallback?.windowGlowInner ?? const Color(0xFFFFF9E8)),
      windowGlowOuter: c(m['windowGlowOuter'], fallback?.windowGlowOuter ?? const Color(0xFFFFF0C0)),
      catPawBeans: c(m['catPawBeans'], fallback?.catPawBeans ?? const Color(0xFFFFB0A3)),
      chimneyBrick: c(m['chimneyBrick'], fallback?.chimneyBrick ?? const Color(0xFFB8775B)),
      chimneyCap: c(m['chimneyCap'], fallback?.chimneyCap ?? const Color(0xFF7D6B5A)),
      timberLight: c(m['timberLight'], fallback?.timberLight ?? const Color(0xFFA8794E)),
      timberDark: c(m['timberDark'], fallback?.timberDark ?? const Color(0xFF8E633D)),
      ivyStem: c(m['ivyStem'], fallback?.ivyStem ?? const Color(0xFF708A58)),
      ivyLeaf: c(m['ivyLeaf'], fallback?.ivyLeaf ?? const Color(0xFF88A86C)),
      doorPlanks: c(m['doorPlanks'], fallback?.doorPlanks ?? const Color(0xFF4A3E37)),
      inputFocusFill: c(m['inputFocusFill'], fallback?.inputFocusFill ?? const Color(0xFFFFF9E6)),
      logTitleOutline: c(m['logTitleOutline'], fallback?.logTitleOutline ?? const Color(0xFF2C221A)),
      logTitleShadow: c(m['logTitleShadow'], fallback?.logTitleShadow ?? const Color(0xFF1E1712)),
    );
  }
}

/// 🎨 โมเดลชุดพาเลทสี (Color Palette Model)
class ColorPaletteModel {
  final String key;
  final String name;
  final bool isUnlocked;
  final UnlockType unlockType;
  final List<Color> previewColors;
  final PaletteTokens light;
  final PaletteTokens dark;

  const ColorPaletteModel({
    required this.key,
    required this.name,
    required this.isUnlocked,
    required this.unlockType,
    required this.previewColors,
    required this.light,
    required this.dark,
  });

  PaletteTokens getTokens({required bool isDark}) => isDark ? dark : light;

  factory ColorPaletteModel.fromMap(Map<String, dynamic> map) {
    final previewList = (map['previewColors'] as List<dynamic>?) ?? [];
    final previewColors = previewList
        .map((hex) => ColorUtils.parse(hex, fallback: const Color(0xFFE07A5F)))
        .toList();

    final lightMap = (map['light'] as Map<String, dynamic>?) ?? {};
    final darkMap = (map['dark'] as Map<String, dynamic>?) ?? {};

    return ColorPaletteModel(
      key: map['key'] as String? ?? 'cozy-classic',
      name: map['name'] as String? ?? '🌅 Cozy Classic',
      isUnlocked: map['isUnlocked'] as bool? ?? true,
      unlockType: UnlockType.fromString(map['unlockType'] as String?),
      previewColors: previewColors.isNotEmpty
          ? previewColors
          : const [Color(0xFFFFFDF7), Color(0xFFE07A5F), Color(0xFF81B29A)],
      light: PaletteTokens.fromMap(lightMap),
      dark: PaletteTokens.fromMap(darkMap),
    );
  }
}
