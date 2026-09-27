import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/castle_theme.dart';
import '../providers/auth_state_provider.dart';
import '../widgets/castle_auth_form.dart';
import '../widgets/castle_cat_mascot.dart';
import '../widgets/castle_cottage_body.dart';
import '../widgets/castle_door_section.dart';
import '../widgets/castle_foundation_stones.dart';
import '../widgets/castle_legal_footer.dart';
import '../widgets/castle_roof_section.dart';

/// 🏰 Level 3 Orchestrator: Storybook Castle Login & Sign-Up View
/// Composes modular Lego components (Roof, Cat Mascot, Cottage Body, Auth Form, Door, Foundation, Footer)
/// into a cozy, responsive, 120fps animated single-viewport authentication experience.
class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  // 📐 Layout & Keyboard Adaptive Constants
  static const double _kKeyboardHeightThreshold = 180.0;
  static const double _kPasswordBottomBaseline = 504.0;
  static const double _kDefaultScale = 1.05;
  static const double _kMinScale = 0.70;
  static const Duration _kKeyboardAnimDuration = Duration(milliseconds: 320);
  static const Curve _kKeyboardAnimCurve = Curves.easeOutCubic;

  // Mode & UI States
  bool _isSignUp = false;
  bool _isLoading = false;
  bool _isResetPasswordLoading = false;
  bool _isPasswordHidden = true;

  // 🐱 Interactive Cat Mascot States
  // 0: Idle, 1: Covering Eyes, 2: Peeking, 3: Looking Down at Form
  int _catState = 0;
  int _prevCatState = 0;

  // Animation Controllers
  late final AnimationController _idleAnimController;
  late final AnimationController _blinkAnimController;
  late final AnimationController _pawAnimController;
  late final AnimationController _catTapAnimController;
  late final AnimationController _modeAnimController;

  // Animations
  late final Animation<double> _catBreatheAnim;
  late final Animation<double> _smokePuffAnim;
  late final Animation<double> _lanternSwayAnim;
  late final Animation<double> _pawTransitionAnim;
  late final Animation<double> _catJumpAnim;
  late final Animation<double> _modeTransitionAnim;

  @override
  void initState() {
    super.initState();

    // 1. Cozy Idle Ambient Animations (3.8s loop)
    _idleAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3800),
    )..repeat(reverse: true);

    _catBreatheAnim = Tween<double>(begin: 0.0, end: 1.8).animate(
      CurvedAnimation(parent: _idleAnimController, curve: Curves.easeInOutSine),
    );

    _smokePuffAnim = Tween<double>(begin: 0.0, end: -12.0).animate(
      CurvedAnimation(parent: _idleAnimController, curve: Curves.easeInOutQuad),
    );

    _lanternSwayAnim = Tween<double>(begin: -0.05, end: 0.05).animate(
      CurvedAnimation(parent: _idleAnimController, curve: Curves.easeInOutSine),
    );

    // 2. Natural Blinking Loop (4.2s cycle)
    _blinkAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();

    // 3. Smooth Paw State Transition (320ms snappy spring)
    _pawAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );

    _pawTransitionAnim = CurvedAnimation(
      parent: _pawAnimController,
      curve: Curves.easeOutBack,
    );

    // 4. Cat Tap Joyful Jump (400ms bounce)
    _catTapAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _catJumpAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -8.0).chain(CurveTween(curve: Curves.easeOutQuad)), weight: 45),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 0.0).chain(CurveTween(curve: Curves.bounceOut)), weight: 55),
    ]).animate(_catTapAnimController);

    // 5. Dual-Atmosphere Mode Transition (Sunset Terracotta <-> Morning Meadow Sage, 450ms)
    _modeAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _modeTransitionAnim = CurvedAnimation(
      parent: _modeAnimController,
      curve: Curves.easeInOutCubic,
    );

    // Focus Listeners for Interactive Peekaboo Reactions
    _emailFocus.addListener(_onFocusChange);
    _passwordFocus.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    final int nextState;
    if (_passwordFocus.hasFocus) {
      nextState = _isPasswordHidden ? 1 : 2;
    } else if (_emailFocus.hasFocus) {
      nextState = 3;
    } else {
      nextState = 0;
    }

    if (nextState != _catState) {
      setState(() {
        _prevCatState = _catState;
        _catState = nextState;
        _pawAnimController.forward(from: 0.0);
      });
    }

    // State updated for focus highlighting
  }

  @override
  void dispose() {
    _idleAnimController.dispose();
    _blinkAnimController.dispose();
    _pawAnimController.dispose();
    _catTapAnimController.dispose();
    _modeAnimController.dispose();
    _emailFocus.removeListener(_onFocusChange);
    _passwordFocus.removeListener(_onFocusChange);
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _switchMode(bool signUp) {
    if (_isSignUp == signUp) return;
    HapticFeedback.selectionClick();
    setState(() {
      _isSignUp = signUp;
      if (_isSignUp) {
        _modeAnimController.forward();
      } else {
        _modeAnimController.reverse();
      }
    });
  }

  void _togglePasswordEye() {
    HapticFeedback.lightImpact();
    setState(() {
      _isPasswordHidden = !_isPasswordHidden;
      if (_passwordFocus.hasFocus) {
        _prevCatState = _catState;
        _catState = _isPasswordHidden ? 1 : 2;
        _pawAnimController.forward(from: 0.0);
      }
    });
  }

  void _clearEmail() {
    HapticFeedback.lightImpact();
    _emailController.clear();
    _emailFocus.requestFocus();
  }

  void _showCozyToast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.prompt(
            color: AppColors.woodDark,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        backgroundColor: AppColors.butterToast,
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.woodDark, width: 2),
        ),
        duration: const Duration(milliseconds: 2400),
      ),
    );
  }

  Future<void> _showStorybookDialog({
    required String title,
    required String message,
    String confirmLabel = 'ตกลง',
    VoidCallback? onConfirm,
    String? secondaryLabel,
    VoidCallback? onSecondary,
  }) async {
    if (!mounted) return;
    return showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.butterToast,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.woodDark, width: 2.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x333D271D),
                  blurRadius: 16,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.itim(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.woodDark,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.prompt(
                    fontSize: 13.5,
                    height: 1.5,
                    color: AppColors.woodDark,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    if (secondaryLabel != null) ...[
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.woodDark, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            onSecondary?.call();
                          },
                          child: Text(
                            secondaryLabel,
                            style: GoogleFonts.prompt(
                              color: AppColors.woodDark,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.terracotta,
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: AppColors.woodDark, width: 1.5),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          onConfirm?.call();
                        },
                        child: Text(
                          confirmLabel,
                          style: GoogleFonts.prompt(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleForgotPassword() async {
    if (_isResetPasswordLoading) return;

    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showCozyToast('กรุณากรอกอีเมลด้านบน เพื่อรับลิงก์รีเซ็ตรหัสผ่าน');
      _emailFocus.requestFocus();
      return;
    }

    HapticFeedback.lightImpact();
    setState(() => _isResetPasswordLoading = true);

    try {
      final authRepo = ref.read(authRepositoryProvider);
      final error = await authRepo.resetPassword(email);
      if (error == null) {
        _showCozyToast('ส่งลิงก์รีเซ็ตรหัสผ่านไปที่ $email เรียบร้อย');
      } else {
        _showCozyToast('ไม่สามารถส่งลิงก์ได้: $error');
      }
    } catch (e) {
      _showCozyToast('เกิดข้อผิดพลาด: $e');
    } finally {
      if (mounted) setState(() => _isResetPasswordLoading = false);
    }
  }

  Future<void> _submitGoogle() async {
    HapticFeedback.mediumImpact();
    _showCozyToast('กำลังเชื่อมต่อกับ Google...');

    try {
      final authRepo = ref.read(authRepositoryProvider);
      final success = await authRepo.signInWithGoogle();
      if (!success && mounted) {
        _showCozyToast('ไม่สามารถเปิดหน้าต่าง Google Login ได้');
      }
    } catch (e) {
      _showCozyToast('เข้าสู่ระบบด้วย Google ไม่สำเร็จ: $e');
    }
  }

  Future<void> _submitDoor() async {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.heavyImpact();
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final authRepo = ref.read(authRepositoryProvider);

    setState(() => _isLoading = true);
    HapticFeedback.mediumImpact();

    try {
      if (_isSignUp) {
        final outcome = await authRepo.signUpWithEmail(
          email: email,
          password: password,
        );

        if (outcome.isSuccess) {
          if (outcome.requiresEmailConfirmation) {
            await _showStorybookDialog(
              title: 'ส่งนกพิราบนำสารแล้ว ✉️',
              message: 'ระบบได้ส่งลิงก์ยืนยันตัวตนไปที่อีเมล\n$email\n\nกรุณาเปิดอีเมลและกดยืนยันตัวตน ก่อนกลับมาเปิดประตูเข้าสู่ระบบนะเหมียว!',
              confirmLabel: 'ไปหน้าเข้าสู่ระบบ',
              onConfirm: () {
                _switchMode(false);
              },
            );
          } else {
            _showCozyToast('ยินดีต้อนรับสมาชิกใหม่ แจกปฏิทินเล่มแรกให้แล้ว');
          }
        } else {
          _showCozyToast(outcome.errorMessage ?? 'สมัครสมาชิกไม่สำเร็จ');
        }
      } else {
        final outcome = await authRepo.signInWithEmail(
          email: email,
          password: password,
        );

        if (outcome.isSuccess) {
          _showCozyToast('ประตูเปิดออกแล้ว ยินดีต้อนรับกลับบ้าน');
        } else {
          if (outcome.emailNotConfirmed) {
            await _showStorybookDialog(
              title: 'ยังไม่ได้ยืนยันอีเมล 🕊️',
              message: 'อีเมลนี้ยังไม่ได้รับการยืนยันตัวตน\nกรุณาตรวจสอบลิงก์ในกล่องจดหมายของคุณก่อนเข้าใช้งาน\n\nต้องการให้นกพิราบส่งลิงก์ยืนยันใหม่อีกครั้งหรือไม่?',
              confirmLabel: 'ส่งลิงก์อีกครั้ง',
              onConfirm: () async {
                final err = await authRepo.resendConfirmation(email);
                if (err == null) {
                  _showCozyToast('ส่งลิงก์ยืนยันตัวตนใหม่อีกครั้งไปที่ $email แล้ว');
                } else {
                  _showCozyToast('ไม่สามารถส่งลิงก์ได้: $err');
                }
              },
              secondaryLabel: 'ปิด',
            );
          } else {
            _showCozyToast(outcome.errorMessage ?? 'เข้าสู่ระบบไม่สำเร็จ');
          }
        }
      }
    } catch (e) {
      _showCozyToast('เกิดข้อผิดพลาด: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // 💡 ตรวจสอบคีย์บอร์ดรูปเต็ม (Full docked keyboard) ไม่นับคีย์บอร์ดแบบลอย (Floating keyboard)
    final view = View.of(context);
    final keyboardHeight = view.viewInsets.bottom / view.devicePixelRatio;
    final isFullKeyboardOpen = keyboardHeight > _kKeyboardHeightThreshold;

    final media = MediaQuery.of(context);
    final screenHeight = media.size.height;
    final topPadding = media.padding.top;
    final availableHeight = screenHeight - keyboardHeight - topPadding - 18.0;

    // 🎯 คำนวณสเกลแบบพอดีเป๊ะตามพิกัดขอบล่างของช่องใส่รหัสผ่าน (~504dp)
    final double targetScale = isFullKeyboardOpen
        ? (availableHeight / _kPasswordBottomBaseline).clamp(_kMinScale, _kDefaultScale)
        : _kDefaultScale;

    final targetAlignment = isFullKeyboardOpen ? Alignment.topCenter : Alignment.center;

    return AnimatedBuilder(
      animation: _modeTransitionAnim,
      builder: (context, _) {
        final t = _modeTransitionAnim.value;
        final atmosphere = CastleAtmosphereTheme.lerp(
          CastleAtmosphereTheme.terracotta,
          CastleAtmosphereTheme.sage,
          t,
        );
        final currentPrimary = atmosphere.primary;
        final currentDark = atmosphere.dark;
        final currentBg = atmosphere.background;

        return Scaffold(
          backgroundColor: currentBg,
          resizeToAvoidBottomInset: false,
          body: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            behavior: HitTestBehavior.opaque,
            child: SafeArea(
              child: AnimatedAlign(
                alignment: targetAlignment,
                duration: _kKeyboardAnimDuration,
                curve: _kKeyboardAnimCurve,
                child: AnimatedScale(
                  alignment: targetAlignment,
                  scale: targetScale,
                  duration: _kKeyboardAnimDuration,
                  curve: _kKeyboardAnimCurve,
                  child: SingleChildScrollView(
                    physics: isFullKeyboardOpen
                        ? const BouncingScrollPhysics()
                        : const NeverScrollableScrollPhysics(),
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 340),
                        // ⚡ RepaintBoundary: ป้องกันการ Repaint พื้นหลัง ช่วยให้มือถือสเปกต่ำลื่นไหล 60/120fps
                        child: RepaintBoundary(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // 🏡 LEGO 1: Gable Roof, Chimney & Peekaboo Cat Mascot (Preserved Proportions)
                              CastleRoofSection(
                                atmosphere: atmosphere,
                                smokePuffAnim: _smokePuffAnim,
                                catMascot: CastleCatMascotWidget(
                                  atmosphere: atmosphere,
                                  catState: _catState,
                                  prevCatState: _prevCatState,
                                  breatheAnim: _catBreatheAnim,
                                  blinkAnim: _blinkAnimController,
                                  pawTransitionAnim: _pawTransitionAnim,
                                  jumpAnim: _catJumpAnim,
                                  onCatTapped: () => _catTapAnimController.forward(from: 0.0),
                                ),
                              ),

                              // 🏰 LEGO 2: Cottage Body with Timber Posts, Ivy, Lantern, Form & Door
                              Transform.translate(
                                offset: const Offset(0, -6),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CastleCottageBody(
                                      lanternSwayAnim: _lanternSwayAnim,
                                      form: CastleAuthForm(
                                        formKey: _formKey,
                                        primary: currentPrimary,
                                        dark: currentDark,
                                        isSignUp: _isSignUp,
                                        isLoading: _isLoading,
                                        isResetPasswordLoading: _isResetPasswordLoading,
                                        emailController: _emailController,
                                        emailFocus: _emailFocus,
                                        passwordController: _passwordController,
                                        passwordFocus: _passwordFocus,
                                        isPasswordHidden: _isPasswordHidden,
                                        onSwitchMode: _switchMode,
                                        onSubmitGoogle: _submitGoogle,
                                        onForgotPassword: _handleForgotPassword,
                                        onTogglePasswordEye: _togglePasswordEye,
                                        onSubmitDoor: _submitDoor,
                                        onClearEmail: _clearEmail,
                                      ),
                                      door: CastleDoorSection(
                                        primary: currentPrimary,
                                        dark: currentDark,
                                        isSignUp: _isSignUp,
                                        isLoading: _isLoading,
                                        onSubmit: _submitDoor,
                                      ),
                                    ),

                                    // 🪨 LEGO 3: Foundation Cobblestones
                                    const CastleFoundationStones(),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 6),

                              // 📜 LEGO 4: Legal Terms & Privacy Policy Footer
                              CastleLegalFooter(
                                linkColor: currentDark,
                                onTermsTap: () => _showCozyToast(
                                  'เงื่อนไขการให้บริการ: ปราสาทแมวดูแลข้อมูลอย่างอบอุ่น',
                                ),
                                onPrivacyTap: () => _showCozyToast(
                                  'นโยบายความเป็นส่วนตัว: ข้อมูลของคุณปลอดภัย 100%',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
