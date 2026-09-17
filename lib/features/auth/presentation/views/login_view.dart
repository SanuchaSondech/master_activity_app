import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/castle_theme.dart';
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

  // Mode & UI States
  bool _isSignUp = false;
  bool _isLoading = false;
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

  Future<void> _handleForgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showCozyToast('กรุณากรอกอีเมลด้านบน เพื่อรับลิงก์รีเซ็ตรหัสผ่าน');
      _emailFocus.requestFocus();
      return;
    }

    try {
      final supabase = ref.read(supabaseClientProvider);
      if (supabase != null) {
        await supabase.auth.resetPasswordForEmail(email);
        _showCozyToast('ส่งลิงก์รีเซ็ตรหัสผ่านไปที่ $email เรียบร้อย');
      } else {
        _showCozyToast('ระบบทดสอบ: ส่งลิงก์รีเซ็ตไปที่ $email');
      }
    } catch (e) {
      _showCozyToast('ไม่สามารถส่งลิงก์ได้: ${e.toString().replaceAll('Exception: ', '')}');
    }
  }

  Future<void> _submitGoogle() async {
    HapticFeedback.mediumImpact();
    _showCozyToast('กำลังเชื่อมต่อกับ Google...');

    try {
      final supabase = ref.read(supabaseClientProvider);
      if (supabase != null) {
        await supabase.auth.signInWithOAuth(
          OAuthProvider.google,
          redirectTo: kIsWeb ? null : 'io.supabase.masteractivityapp://login-callback/',
        );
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
    final supabase = ref.read(supabaseClientProvider);

    setState(() => _isLoading = true);
    HapticFeedback.mediumImpact();

    try {
      if (supabase == null) {
        await Future.delayed(const Duration(milliseconds: 700));
        _showCozyToast('ยินดีต้อนรับสู่ปราสาทแมว (โหมด Offline)');
        return;
      }

      if (_isSignUp) {
        await supabase.auth.signUp(email: email, password: password);
        _showCozyToast('ยินดีต้อนรับสมาชิกใหม่ แจกปฏิทินเล่มแรกให้แล้ว');
      } else {
        await supabase.auth.signInWithPassword(email: email, password: password);
        _showCozyToast('ประตูเปิดออกแล้ว ยินดีต้อนรับกลับบ้าน');
      }
    } on AuthException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('invalid login credentials') || msg.contains('invalid_grant')) {
        _showCozyToast('อีเมลหรือรหัสผ่านไม่ถูกต้อง');
      } else if (msg.contains('user already registered') || msg.contains('already exists')) {
        _showCozyToast('อีเมลนี้มีผู้ลงทะเบียนไว้แล้ว');
      } else {
        _showCozyToast(e.message);
      }
    } catch (e) {
      _showCozyToast('เกิดข้อผิดพลาด: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
                final isKeyboardOpen = keyboardHeight > 0;

                return Center(
                  child: SingleChildScrollView(
                    physics: isKeyboardOpen
                        ? const ClampingScrollPhysics()
                        : const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: isKeyboardOpen ? 28 : 16,
                    ),
                    // 🔍 Global 8% scale applied across all composed lego parts
                    child: Transform.scale(
                      scale: 1.08,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 340),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // 🏡 LEGO 1: Gable Roof, Chimney & Peekaboo Cat Mascot
                            CastleRoofSection(
                              atmosphere: atmosphere,
                              isKeyboardOpen: isKeyboardOpen,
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
                );
              },
            ),
          ),
        );
      },
    );
  }
}
