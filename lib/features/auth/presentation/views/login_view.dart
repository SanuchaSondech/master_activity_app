import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../../../../core/widgets/motion/auto_pause_animation_mixin.dart';
import '../providers/auth_notifier_provider.dart';
import '../widgets/castle_auth_layout.dart';
import '../widgets/storybook_dialog.dart';

/// 🏰 Level 3 Presentation Shell: Storybook Castle Login & Sign-Up View
/// ทำหน้าที่เป็น Shell Orchestrator ควบคุมอนิเมชัน การจัดสเกลตามแป้นพิมพ์
/// และเชื่อมต่อกับ [AuthNotifier] ตามข้อกำหนด Phase 2 Task 2.3.3
class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView>
    with TickerProviderStateMixin, WidgetsBindingObserver, AutoPauseAnimationMixin<LoginView> {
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
  bool _isResetPasswordLoading = false;
  bool _isPasswordHidden = true;

  // 🐱 Interactive Cat Mascot States
  // 0: Idle, 1: Covering Eyes, 2: Peeking, 3: Looking Down at Form
  int _catState = 0;
  int _prevCatState = 0;

  // Animation Controllers
  late final AnimationController _idleAnimController;
  late final AnimationController _catTailAnimController;
  late final AnimationController _blinkAnimController;
  late final AnimationController _pawAnimController;
  late final AnimationController _catTapAnimController;
  late final AnimationController _modeAnimController;

  // Animations
  late final Animation<double> _catBreatheAnim;
  late final Animation<double> _catTailAnim;
  late final Animation<double> _smokePuffAnim;
  late final Animation<double> _lanternSwayAnim;
  late final Animation<double> _pawTransitionAnim;
  late final Animation<double> _catJumpAnim;
  late final Animation<double> _modeTransitionAnim;

  @override
  List<AnimationController> get ambientControllers => [
        _idleAnimController,
        _catTailAnimController,
        _blinkAnimController,
      ];

  @override
  void initState() {
    super.initState();

    // 1. Cozy Idle Ambient Animations (3.8s loop)
    _idleAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3800),
    );
    if (!isFlutterTest) {
      _idleAnimController.repeat(reverse: true);
    }

    _catBreatheAnim = Tween<double>(begin: 0.0, end: 1.8).animate(
      CurvedAnimation(parent: _idleAnimController, curve: Curves.easeInOutSine),
    );

    _smokePuffAnim = Tween<double>(begin: 0.0, end: -12.0).animate(
      CurvedAnimation(parent: _idleAnimController, curve: Curves.easeInOutQuad),
    );

    _lanternSwayAnim = Tween<double>(begin: -0.05, end: 0.05).animate(
      CurvedAnimation(parent: _idleAnimController, curve: Curves.easeInOutSine),
    );

    // 1.5 Balcony Cat Tail Sway (4.0s loop: -8° to +12°)
    _catTailAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );
    if (!isFlutterTest) {
      _catTailAnimController.repeat(reverse: true);
    }

    _catTailAnim = Tween<double>(begin: -0.14, end: 0.21).animate(
      CurvedAnimation(parent: _catTailAnimController, curve: Curves.easeInOut),
    );

    // 2. Natural Blinking Loop (4.2s cycle)
    _blinkAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );
    if (!isFlutterTest) {
      _blinkAnimController.repeat();
    }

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
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -8.0).chain(CurveTween(curve: Curves.easeOutQuad)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -8.0, end: 0.0).chain(CurveTween(curve: Curves.bounceOut)),
        weight: 55,
      ),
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
  }

  @override
  void dispose() {
    _idleAnimController.dispose();
    _catTailAnimController.dispose();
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
    final palette = context.palette;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.prompt(
            color: palette.woodDark,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        backgroundColor: palette.butterToast,
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: palette.woodDark, width: 2),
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
    return StorybookDialog.show(
      context: context,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      onConfirm: onConfirm,
      secondaryLabel: secondaryLabel,
      onSecondary: onSecondary,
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
      final error = await ref.read(authNotifierProvider.notifier).resetPassword(email);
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
      final success = await ref.read(authNotifierProvider.notifier).signInWithGoogle();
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
    final authNotifier = ref.read(authNotifierProvider.notifier);

    HapticFeedback.mediumImpact();

    try {
      if (_isSignUp) {
        final outcome = await authNotifier.signUpWithEmail(
          email: email,
          password: password,
        );

        if (outcome.isSuccess) {
          if (outcome.requiresEmailConfirmation) {
            await _showStorybookDialog(
              title: 'ส่งนกพิราบนำสารแล้ว ✉️',
              message:
                  'ระบบได้ส่งลิงก์ยืนยันตัวตนไปที่อีเมล\n$email\n\nกรุณาเปิดอีเมลและกดยืนยันตัวตน ก่อนกลับมาเปิดประตูเข้าสู่ระบบนะเหมียว!',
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
        final outcome = await authNotifier.signInWithEmail(
          email: email,
          password: password,
        );

        if (outcome.isSuccess) {
          _showCozyToast('ประตูเปิดออกแล้ว ยินดีต้อนรับกลับบ้าน');
        } else {
          if (outcome.emailNotConfirmed) {
            await _showStorybookDialog(
              title: 'ยังไม่ได้ยืนยันอีเมล 🕊️',
              message:
                  'อีเมลนี้ยังไม่ได้รับการยืนยันตัวตน\nกรุณาตรวจสอบลิงก์ในกล่องจดหมายของคุณก่อนเข้าใช้งาน\n\nต้องการให้นกพิราบส่งลิงก์ยืนยันใหม่อีกครั้งหรือไม่?',
              confirmLabel: 'ส่งลิงก์อีกครั้ง',
              onConfirm: () async {
                final err = await authNotifier.resendConfirmation(email);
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final view = View.of(context);
    final keyboardHeight = view.viewInsets.bottom / view.devicePixelRatio;
    final isFullKeyboardOpen = keyboardHeight > _kKeyboardHeightThreshold;

    final media = MediaQuery.of(context);
    final screenHeight = media.size.height;
    final topPadding = media.padding.top;
    final availableHeight = screenHeight - keyboardHeight - topPadding - 18.0;

    final double targetScale = isFullKeyboardOpen
        ? (availableHeight / _kPasswordBottomBaseline).clamp(_kMinScale, _kDefaultScale)
        : _kDefaultScale;

    final targetAlignment = isFullKeyboardOpen ? Alignment.topCenter : Alignment.center;
    final isLoading = ref.watch(authNotifierProvider).isLoading;

    final colors = context.colors;

    return AnimatedBuilder(
      animation: _modeTransitionAnim,
      builder: (context, _) {
        final t = _modeTransitionAnim.value;
        final currentBg = Color.lerp(colors.authBackground, colors.authBackgroundSage, t) ?? colors.authBackground;
        final currentPrimary = Color.lerp(colors.castleRoof, colors.castleRoofSage, t) ?? colors.castleRoof;
        final currentDark = Color.lerp(colors.castleRoofDark, colors.castleRoofSageDark, t) ?? colors.castleRoofDark;
        final catFur = Color.lerp(colors.catFur, colors.catFurSage, t) ?? colors.catFur;
        final catStripe = Color.lerp(colors.catStripe, colors.catStripeSage, t) ?? colors.catStripe;
        final catInnerEar = Color.lerp(colors.catInnerEar, colors.catInnerEarSage, t) ?? colors.catInnerEar;
        final catNose = Color.lerp(colors.catNose, colors.catNoseSage, t) ?? colors.catNose;
        final catEye = Color.lerp(colors.catEye, colors.catEyeSage, t) ?? colors.catEye;
        final catBlush = Color.lerp(colors.catBlush, colors.catBlushSage, t) ?? colors.catBlush;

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
                        child: CastleAuthLayout(
                          primary: currentPrimary,
                          dark: currentDark,
                          catFur: catFur,
                          catInnerEar: catInnerEar,
                          catStripe: catStripe,
                          catBlush: catBlush,
                          catNose: catNose,
                          catEye: catEye,
                          smokePuffAnim: _smokePuffAnim,
                          lanternSwayAnim: _lanternSwayAnim,
                          catState: _catState,
                          prevCatState: _prevCatState,
                          catBreatheAnim: _catBreatheAnim,
                          catJumpAnim: _catJumpAnim,
                          catTailAnim: _catTailAnim,
                          blinkAnim: _blinkAnimController,
                          pawTransitionAnim: _pawTransitionAnim,
                          onCatTapped: () => _catTapAnimController.forward(from: 0.0),
                          formKey: _formKey,
                          isSignUp: _isSignUp,
                          isLoading: isLoading,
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
                          onTermsTap: () => _showCozyToast(
                            'เงื่อนไขการให้บริการ: ปราสาทแมวดูแลข้อมูลอย่างอบอุ่น',
                          ),
                          onPrivacyTap: () => _showCozyToast(
                            'นโยบายความเป็นส่วนตัว: ข้อมูลของคุณปลอดภัย 100%',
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
