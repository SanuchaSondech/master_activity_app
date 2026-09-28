import 'package:flutter/material.dart';
import '../../utils/color_utils.dart';
import '../base/app_theme_colors.dart';

/// 🎨 AppThemeColors ที่สร้างจาก JSON Map แบบไดนามิก
class JsonThemeColors extends AppThemeColors {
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

  JsonThemeColors.fromMap(Map<String, dynamic> m, {AppThemeColors? fallback})
      : background = _c(m['background'], fallback?.background ?? const Color(0xFFFFFDF7)),
        surface = _c(m['surface'], fallback?.surface ?? const Color(0xFFFAF6EE)),
        surfaceVariant = _c(m['surfaceVariant'], fallback?.surfaceVariant ?? const Color(0xFFF5EFE6)),
        border = _c(m['border'], fallback?.border ?? const Color(0xFFE5DDD3)),
        divider = _c(m['divider'], fallback?.divider ?? const Color(0xFFF0ECE3)),

        textPrimary = _c(m['textPrimary'], fallback?.textPrimary ?? const Color(0xFF3D405B)),
        textSecondary = _c(m['textSecondary'], fallback?.textSecondary ?? const Color(0xFF8D99AE)),
        textHint = _c(m['textHint'], fallback?.textHint ?? const Color(0xFFB0A8A0)),
        textDisabled = _c(m['textDisabled'], fallback?.textDisabled ?? const Color(0xFFC7BEB5)),
        textMuted = _c(m['textMuted'], fallback?.textMuted ?? const Color(0xFF4A4E69)),

        primary = _c(m['primary'], fallback?.primary ?? const Color(0xFFE07A5F)),
        primaryDark = _c(m['primaryDark'], fallback?.primaryDark ?? const Color(0xFFB3583F)),
        secondary = _c(m['secondary'], fallback?.secondary ?? const Color(0xFF81B29A)),
        accent = _c(m['accent'], fallback?.accent ?? const Color(0xFFD97736)),

        woodDark = _c(m['woodDark'], fallback?.woodDark ?? const Color(0xFF4A3E37)),
        woodFrame = _c(m['woodFrame'], fallback?.woodFrame ?? const Color(0xFF7D5333)),
        woodWarm = _c(m['woodWarm'], fallback?.woodWarm ?? const Color(0xFFB88554)),
        woodMuted = _c(m['woodMuted'], fallback?.woodMuted ?? const Color(0xFF9C8573)),
        wallPaper = _c(m['wallPaper'], fallback?.wallPaper ?? const Color(0xFFFFFDF8)),
        brassGold = _c(m['brassGold'], fallback?.brassGold ?? const Color(0xFFF4A261)),
        butterToast = _c(m['butterToast'], fallback?.butterToast ?? const Color(0xFFFFF1C5)),
        stoneBase = _c(m['stoneBase'], fallback?.stoneBase ?? const Color(0xFF8E7C6C)),
        stoneDark = _c(m['stoneDark'], fallback?.stoneDark ?? const Color(0xFF6E5E50)),

        success = _c(m['success'], fallback?.success ?? const Color(0xFF81B29A)),
        warning = _c(m['warning'], fallback?.warning ?? const Color(0xFFF2CC8F)),
        error = _c(m['error'], fallback?.error ?? const Color(0xFFD64545)),
        errorLight = _c(m['errorLight'], fallback?.errorLight ?? const Color(0xFFE57373)),
        danger = _c(m['danger'], fallback?.danger ?? const Color(0xFFD64545)),
        holiday = _c(m['holiday'], fallback?.holiday ?? const Color(0xFF8A817C)),
        holidayBg = _c(m['holidayBg'], fallback?.holidayBg ?? const Color(0xFFF7F5F0)),
        holidayBorder = _c(m['holidayBorder'], fallback?.holidayBorder ?? const Color(0xFFE5DDD3)),

        buttonPrimary = _c(m['buttonPrimary'], fallback?.buttonPrimary ?? const Color(0xFFE07A5F)),
        buttonPrimaryText = _c(m['buttonPrimaryText'], fallback?.buttonPrimaryText ?? Colors.white),
        buttonSecondary = _c(m['buttonSecondary'], fallback?.buttonSecondary ?? const Color(0xFFFAF6EE)),
        buttonDanger = _c(m['buttonDanger'], fallback?.buttonDanger ?? const Color(0xFFD64545)),

        postitYellow = _c(m['postitYellow'], fallback?.postitYellow ?? const Color(0xFFFEF9C3)),
        postitYellowBorder = _c(m['postitYellowBorder'], fallback?.postitYellowBorder ?? const Color(0xFFFDE047)),
        postitYellowText = _c(m['postitYellowText'], fallback?.postitYellowText ?? const Color(0xFF713F12)),
        postitPink = _c(m['postitPink'], fallback?.postitPink ?? const Color(0xFFFFD6BA)),
        postitPinkText = _c(m['postitPinkText'], fallback?.postitPinkText ?? const Color(0xFF592500)),
        postitGreen = _c(m['postitGreen'], fallback?.postitGreen ?? const Color(0xFFD8E2DC)),
        postitGreenText = _c(m['postitGreenText'], fallback?.postitGreenText ?? const Color(0xFF1B4332)),
        postitBlue = _c(m['postitBlue'], fallback?.postitBlue ?? const Color(0xFFBEE1E6)),
        postitBlueText = _c(m['postitBlueText'], fallback?.postitBlueText ?? const Color(0xFF1D3557)),
        postitPurple = _c(m['postitPurple'], fallback?.postitPurple ?? const Color(0xFFE0C3FC)),
        postitPurpleText = _c(m['postitPurpleText'], fallback?.postitPurpleText ?? const Color(0xFF4A126B));

  static Color _c(dynamic val, Color fallback) {
    return ColorUtils.parse(val, fallback: fallback);
  }
}
