import 'package:flutter/material.dart';

/// 🎨 สัญญาบังคับแม่แบบของระบบสี (Abstract Contract - AppThemeColors)
/// กำหนดโทเค็นสีทั้งหมดที่ทุกพาเลทต้องมี
abstract class AppThemeColors {
  const AppThemeColors();

  Color get background;
  Color get surface;
  Color get surfaceVariant;
  Color get border;
  Color get divider;

  Color get textPrimary;
  Color get textSecondary;
  Color get textHint;
  Color get textDisabled;
  Color get textMuted;

  Color get primary;
  Color get primaryDark;
  Color get secondary;
  Color get accent;

  Color get woodDark;
  Color get woodFrame;
  Color get woodWarm;
  Color get woodMuted;
  Color get wallPaper;
  Color get brassGold;
  Color get butterToast;
  Color get stoneBase;
  Color get stoneDark;

  Color get success;
  Color get warning;
  Color get error;
  Color get errorLight;
  Color get danger;
  Color get holiday;
  Color get holidayBg;
  Color get holidayBorder;

  Color get buttonPrimary;
  Color get buttonPrimaryText;
  Color get buttonSecondary;
  Color get buttonDanger;

  Color get postitYellow;
  Color get postitYellowBorder;
  Color get postitYellowText;
  Color get postitPink;
  Color get postitPinkText;
  Color get postitGreen;
  Color get postitGreenText;
  Color get postitBlue;
  Color get postitBlueText;
  Color get postitPurple;
  Color get postitPurpleText;

  // 🏰 Castle Atmosphere & Auth Tokens
  Color get castleRoof;
  Color get castleRoofDark;
  Color get castleCanvas;
  Color get authBackground;
  Color get authBackgroundSage;
  Color get castleRoofSage;
  Color get castleRoofSageDark;

  // 🐱 Cat Mascot Tokens (Calico / Terracotta Mode)
  Color get catFur;
  Color get catStripe;
  Color get catInnerEar;
  Color get catNose;
  Color get catEye;
  Color get catBlush;

  // 🐱 Cat Mascot Tokens (Russian Blue / Sage Mode)
  Color get catFurSage;
  Color get catStripeSage;
  Color get catInnerEarSage;
  Color get catNoseSage;
  Color get catEyeSage;
  Color get catBlushSage;

  // 🏡 Attic Window & Chimney Tokens
  Color get windowFrameIvory;
  Color get windowGlowInner;
  Color get windowGlowOuter;
  Color get catPawBeans;
  Color get chimneyBrick;
  Color get chimneyCap;

  // 🌲 Cottage Timber, Ivy & Door Tokens
  Color get timberLight;
  Color get timberDark;
  Color get ivyStem;
  Color get ivyLeaf;
  Color get doorPlanks;
  Color get inputFocusFill;

  // 🪵 Rustic Log Title Outline & Shadow Tokens
  Color get logTitleOutline;
  Color get logTitleShadow;
}
