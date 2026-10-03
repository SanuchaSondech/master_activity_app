import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../../../../core/utils/app_assets.dart';

import '../../../../core/widgets/motion/auto_pause_animation_mixin.dart';

/// 🪵 Custom AppBar สไตล์ Storybook / ขอนไม้ธรรมชาติ (Rustic Timber Log Beam)
/// โหลดรูปภาพองค์ประกอบผ่าน SVG Assets ใน [AppAssets.appBar] เพื่อความสะอาดของโค้ด:
/// - `AppAssets.appBar.woodGrain`
/// - `AppAssets.appBar.ivyBranch`
/// - `AppAssets.appBar.sleepingCat`
///
/// มีแอนิเมชันหายใจ (Nap Breathing) และ Micro-interactions ตอบสนองต่อการสัมผัส
/// และประหยัดพลังงานด้วย AutoPauseAnimationMixin (พัก Ticker ทันทีเมื่อพับแอป)
class RusticLogAppBar extends StatefulWidget implements PreferredSizeWidget {
  final VoidCallback? onProfileTap;
  final VoidCallback? onBackTap;
  final bool showBackButton;
  final bool showProfileButton;
  final bool showIvyBranch;
  final String title;

  const RusticLogAppBar({
    super.key,
    this.onProfileTap,
    this.onBackTap,
    this.showBackButton = false,
    this.showProfileButton = true,
    this.showIvyBranch = true,
    this.title = 'Master Activity',
  });

  @override
  Size get preferredSize => const Size.fromHeight(64.0);

  @override
  State<RusticLogAppBar> createState() => _RusticLogAppBarState();
}

class _RusticLogAppBarState extends State<RusticLogAppBar>
    with TickerProviderStateMixin, WidgetsBindingObserver, AutoPauseAnimationMixin<RusticLogAppBar> {
  // 🐱 แอนิเมชันแมว: หายใจ (Idle Nap Breathing, 3200ms) & ดุ๊กดิ๊กเมื่อถูกแตะ (Purr Wiggle)
  late final AnimationController _catBreatheController;
  late final Animation<double> _catBreatheAnimation;

  late final AnimationController _catWiggleController;
  late final Animation<double> _catWiggleAnimation;
  late final Animation<double> _catScalePopAnimation;

  // 🌿 แอนิเมชันเถาไอวี่: สายลมพัดเอื่อยๆ (Ivy Breeze Loop, 4800ms) & สั่นไหวเมื่อถูกแตะ (Ivy Sway)
  late final AnimationController _ivyBreezeController;
  late final Animation<double> _ivyBreezeAnimation;

  late final AnimationController _ivyWiggleController;
  late final Animation<double> _ivyWiggleAnimation;

  // 👤 แอนิเมชันกดปุ่มโปรไฟล์และปุ่มย้อนกลับ
  bool _isProfilePressed = false;
  bool _isBackPressed = false;

  // 💭 สถานะบอลลูนแมวง่วงเมื่อโดนแตะ
  bool _showCatHeart = false;
  Timer? _catHeartTimer;

  @override
  List<AnimationController> get ambientControllers => [
        _catBreatheController,
        _ivyBreezeController,
      ];

  @override
  void initState() {
    super.initState();

    // 1. น้องแมวหายใจเบาๆ ตลอดเวลา (3200ms, Curves.easeInOutSine)
    _catBreatheController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    if (!isFlutterTest) {
      _catBreatheController.repeat(reverse: true);
    }

    _catBreatheAnimation = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _catBreatheController, curve: Curves.easeInOutSine),
    );

    // 2. น้องแมวโดนแตะแล้วดุ๊กดิ๊ก
    _catWiggleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _catWiggleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _catWiggleController, curve: Curves.easeOutBack),
    );

    _catScalePopAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.18).chain(CurveTween(curve: Curves.easeOutQuad)), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.18, end: 1.0).chain(CurveTween(curve: Curves.elasticOut)), weight: 60),
    ]).animate(_catWiggleController);

    // 3. กิ่งเถาไอวี่ไกวตามลมเอื่อยๆ (Ivy Breeze, 4800ms, -1.5° ถึง 1.5°)
    _ivyBreezeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4800),
    );

    if (!isFlutterTest) {
      _ivyBreezeController.repeat(reverse: true);
    }

    _ivyBreezeAnimation = Tween<double>(begin: -0.026, end: 0.026).animate( // ~ -1.5° to 1.5° rad
      CurvedAnimation(parent: _ivyBreezeController, curve: Curves.easeInOutSine),
    );

    // 4. เถาไอวี่สั่นไหวเมื่อถูกแตะ
    _ivyWiggleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _ivyWiggleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ivyWiggleController, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _catHeartTimer?.cancel();
    _catBreatheController.dispose();
    _catWiggleController.dispose();
    _ivyBreezeController.dispose();
    _ivyWiggleController.dispose();
    super.dispose();
  }

  void _handleCatTap() {
    HapticFeedback.mediumImpact();
    setState(() => _showCatHeart = true);
    _catHeartTimer?.cancel();
    _catWiggleController.forward(from: 0.0).then((_) {
      if (mounted) {
        _catHeartTimer = Timer(const Duration(milliseconds: 500), () {
          if (mounted) setState(() => _showCatHeart = false);
        });
      }
    });
  }

  void _handleIvyTap() {
    HapticFeedback.lightImpact();
    _ivyWiggleController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const double toolbarHeight = 64.0;
    const double logBeamHeight = 52.0;
    const double topOffset = (toolbarHeight - logBeamHeight) / 2; // 6.0

    return SafeArea(
      bottom: false,
      child: Transform.translate(
        // เลื่อน AppBar ลงมา 5 px โดยไม่กระทบ layout slot ของ Scaffold / ชั้นวางปฏิทิน
        offset: const Offset(0, 5.0),
        child: SizedBox(
          width: double.infinity,
          height: toolbarHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
              // 🪵 1. ขอนไม้คานหลัก (Log Beam Body)
              Container(
                height: logBeamHeight,
                decoration: BoxDecoration(
                  color: colors.woodWarm,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: colors.woodDark,
                    width: 2.5,
                  ),
                  boxShadow: [
                    // เส้นไฮไลท์ขอบบนภายใน
                    const BoxShadow(
                      color: Color(0x66FFFFFF),
                      offset: Offset(0, 1.5),
                      blurRadius: 0,
                    ),
                    // เงาขอบล่างตามสไตล์ Storybook Cartoony
                    BoxShadow(
                      color: colors.woodDark,
                      offset: const Offset(0, 3.5),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15.5),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // ลวดลายเสี้ยนไม้ธรรมชาติ โหลดจาก SVG Asset
                      Positioned.fill(
                        child: SvgPicture.asset(
                          AppAssets.appBar.woodGrain,
                          fit: BoxFit.fill,
                        ),
                      ),

                      // 🏷️ 2. ชื่อแอป Master Activity ขนาดใหญ่ขึ้น 50% ฟอนต์สีขาว ขอบและเงาสีดำด้านล่าง
                      Center(
                        child: Text(
                          widget.title,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.prompt(
                            fontSize: 24.0,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.5,
                            shadows: [
                              // เงาสีดำด้านล่าง (Bottom drop shadow)
                              Shadow(offset: const Offset(0, 3.0), color: colors.logTitleShadow),
                              Shadow(offset: const Offset(-1.0, 2.5), color: colors.logTitleShadow),
                              Shadow(offset: const Offset(1.0, 2.5), color: colors.logTitleShadow),
                              // ขอบสีดำรอบทิศทาง (Dark outline border)
                              Shadow(offset: const Offset(-1.5, -1.0), color: colors.logTitleOutline),
                              Shadow(offset: const Offset(1.5, -1.0), color: colors.logTitleOutline),
                              Shadow(offset: const Offset(-1.5, 1.0), color: colors.logTitleOutline),
                              Shadow(offset: const Offset(1.5, 1.0), color: colors.logTitleOutline),
                              Shadow(offset: const Offset(0, -1.5), color: colors.logTitleOutline),
                              Shadow(offset: const Offset(0, 1.5), color: colors.logTitleOutline),
                              Shadow(offset: const Offset(-1.5, 0), color: colors.logTitleOutline),
                              Shadow(offset: const Offset(1.5, 0), color: colors.logTitleOutline),
                            ],
                          ),
                        ),
                      ),

                      // 🔙 ปุ่มย้อนกลับ (Back Button) วางตำแหน่งชิดซ้าย
                      if (widget.showBackButton)
                        Positioned(
                          left: 12,
                          child: Tooltip(
                            message: 'ย้อนกลับ',
                            child: GestureDetector(
                              key: const Key('rustic_back_button'),
                              onTapDown: (_) => setState(() => _isBackPressed = true),
                              onTapUp: (_) => setState(() => _isBackPressed = false),
                              onTapCancel: () => setState(() => _isBackPressed = false),
                              onTap: () {
                                HapticFeedback.lightImpact();
                                if (widget.onBackTap != null) {
                                  widget.onBackTap!();
                                } else {
                                  Navigator.maybePop(context);
                                }
                              },
                              child: AnimatedScale(
                                scale: _isBackPressed ? 0.90 : 1.0,
                                duration: const Duration(milliseconds: 100),
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: colors.wallPaper,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: colors.woodDark,
                                      width: 2.0,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: colors.woodDark,
                                        offset: const Offset(0, 2.0),
                                        blurRadius: 0,
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Icon(
                                      Icons.arrow_back_rounded,
                                      color: colors.woodDark,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                      // 👤 3. ปุ่มโปรไฟล์ (Profile Button) วางตำแหน่งชิดขวา
                      if (widget.showProfileButton)
                        Positioned(
                          right: 12,
                          child: Tooltip(
                            message: 'ข้อมูลผู้ใช้งาน',
                            child: GestureDetector(
                              key: const Key('rustic_profile_button'),
                              onTapDown: (_) => setState(() => _isProfilePressed = true),
                              onTapUp: (_) => setState(() => _isProfilePressed = false),
                              onTapCancel: () => setState(() => _isProfilePressed = false),
                              onTap: () {
                                HapticFeedback.lightImpact();
                                widget.onProfileTap?.call();
                              },
                              child: AnimatedScale(
                                scale: _isProfilePressed ? 0.90 : 1.0,
                                duration: const Duration(milliseconds: 100),
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: colors.wallPaper,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: colors.woodDark,
                                      width: 2.0,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: colors.woodDark,
                                        offset: const Offset(0, 2.0),
                                        blurRadius: 0,
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Icon(
                                      Icons.person_rounded,
                                      color: colors.woodDark,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // 🌿 3. เถาไอวี่เกาะขอบคานซ้าย (Ivy Vine: Breeze loop & Tap wiggle, GPU Layer)
              if (widget.showIvyBranch)
                Positioned(
                  left: -2,
                  top: topOffset - 8,
                child: RepaintBoundary(
                  child: GestureDetector(
                    key: const Key('ivy_vine_button'),
                    behavior: HitTestBehavior.opaque,
                    onTap: _handleIvyTap,
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_ivyBreezeAnimation, _ivyWiggleAnimation]),
                      builder: (context, child) {
                        final tapWiggle = math.sin(_ivyWiggleAnimation.value * math.pi * 3) * 0.15;
                        final breezeAngle = _ivyBreezeAnimation.value;
                        return Transform.rotate(
                          angle: breezeAngle + tapWiggle,
                          alignment: Alignment.topLeft,
                          child: child,
                        );
                      },
                      child: SvgPicture.asset(
                        AppAssets.appBar.ivyBranch,
                        width: 48,
                        height: 52,
                      ),
                    ),
                  ),
                ),
              ),

              // 🐱 4. น้องแมวนอนคว่ำหน้าพาดบนคานไม้ อ้วนกลม (Chubby Sleeping Cat Mascot, GPU Layer)
              Positioned(
                right: 56,
                top: topOffset - 22,
                child: RepaintBoundary(
                  child: GestureDetector(
                    key: const Key('cat_mascot_button'),
                    behavior: HitTestBehavior.opaque,
                    onTap: _handleCatTap,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        AnimatedBuilder(
                          animation: Listenable.merge([_catBreatheAnimation, _catWiggleController]),
                          builder: (context, child) {
                            final wiggleAngle = math.sin(_catWiggleAnimation.value * math.pi * 3) * 0.14;
                            final popScale = _catScalePopAnimation.value;
                            final breatheScaleY = _catBreatheAnimation.value;

                            return Transform.scale(
                              scaleX: popScale,
                              scaleY: popScale * breatheScaleY,
                              alignment: Alignment.bottomCenter,
                              child: Transform.rotate(
                                angle: wiggleAngle,
                                alignment: Alignment.bottomCenter,
                                child: child,
                              ),
                            );
                          },
                          child: SvgPicture.asset(
                            AppAssets.appBar.sleepingCat,
                            width: 54,
                            height: 34,
                          ),
                        ),

                        // 💭 ฟองแมวง่วง / ข้อความเมื่อสัมผัส
                        if (_showCatHeart)
                          Positioned(
                            top: -16,
                          right: 12,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.0, end: 1.0),
                            duration: const Duration(milliseconds: 300),
                            builder: (context, val, child) {
                              return Opacity(
                                opacity: val,
                                child: Transform.translate(
                                  offset: Offset(0, -6 * val),
                                  child: child,
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: colors.woodDark, width: 1.2),
                                boxShadow: [
                                  BoxShadow(color: colors.woodDark, offset: const Offset(0, 1.5)),
                                ],
                              ),
                              child: Text(
                                'purr~',
                                style: GoogleFonts.prompt(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: colors.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            ],
          ),
        ),
      ),
    ),
  );
}
}