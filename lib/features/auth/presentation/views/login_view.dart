import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/network/supabase_client_provider.dart';

/// 🏰 Cozy Cat Castle Auth View (Fairy-tale Architecture V10.0)
/// สถาปัตยกรรมปราสาทแมวทรงสูง: หลังคาจั่ว, หน้าต่างไม้เรืองแสง, และประตูบานโค้งใหญ่
class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isSignUpMode = false;
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _obscurePassword = true;
  bool _isDoorPressed = false;

  late AnimationController _idleAnimController;
  late Animation<double> _catBreatheAnim;
  late Animation<double> _smokePuffAnim;

  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _idleAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _catBreatheAnim = Tween<double>(begin: 0.0, end: -4.0).animate(
      CurvedAnimation(parent: _idleAnimController, curve: Curves.easeInOut),
    );

    _smokePuffAnim = Tween<double>(begin: 0.0, end: -8.0).animate(
      CurvedAnimation(parent: _idleAnimController, curve: Curves.easeInOutSine),
    );

    _emailFocus.addListener(() => setState(() {}));
    _passwordFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _idleAnimController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  /// 🌐 Google Sign-In (OAuth Flow)
  Future<void> _handleGoogleSignIn() async {
    HapticFeedback.mediumImpact();
    final supabase = ref.read(supabaseClientProvider);
    if (supabase == null) {
      _showError('ระบบฐานข้อมูลยังไม่พร้อมใช้งาน');
      return;
    }

    setState(() {
      _isGoogleLoading = true;
    });

    try {
      if (kIsWeb) {
        await supabase.auth.signInWithOAuth(
          OAuthProvider.google,
          redirectTo: kDebugMode ? 'http://localhost:3000/' : null,
        );
      } else {
        await supabase.auth.signInWithOAuth(
          OAuthProvider.google,
          redirectTo: 'io.supabase.masteractivity://login-callback/',
        );
      }
    } catch (e) {
      if (mounted) {
        _showError('เกิดข้อผิดพลาดในการเข้าสู่ระบบด้วย Google');
      }
    } finally {
      if (mounted) {
        setState(() => _isGoogleLoading = false);
      }
    }
  }

  /// 🚪 Submit: Grand Castle Gate Push
  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.heavyImpact();

    final supabase = ref.read(supabaseClientProvider);
    if (supabase == null) {
      _showError('ระบบฐานข้อมูลยังไม่พร้อมใช้งาน');
      return;
    }

    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    try {
      if (_isSignUpMode) {
        final res = await supabase.auth.signUp(email: email, password: password);
        if (mounted && res.user != null) {
          _showSuccess('ยินดีต้อนรับสู่ปราสาท Master Activity! แจกปฏิทินเล่มแรกให้แล้ว 🐾');
        }
      } else {
        await supabase.auth.signInWithPassword(email: email, password: password);
      }
    } on AuthException catch (e) {
      if (mounted) {
        if (e.message.contains('Invalid login credentials')) {
          _showError('อีเมลหรือรหัสผ่านไม่ถูกต้อง ลองใหม่อีกครั้งนะ 🐱');
        } else if (e.message.contains('User already registered')) {
          _showError('อีเมลนี้มีเจ้าของแล้ว กรุณาเข้าสู่ระบบด้วยรหัสผ่าน');
        } else {
          _showError(e.message);
        }
      }
    } catch (e) {
      if (mounted) {
        _showError('เกิดปัญหาเครือข่าย กรุณาเชื่อมต่ออินเทอร์เน็ต 📡');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message, style: GoogleFonts.prompt(fontSize: 13, color: Colors.white))),
          ],
        ),
        backgroundColor: const Color(0xFFE07A5F),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.prompt(fontSize: 13, color: Colors.white)),
        backgroundColor: const Color(0xFF81B29A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isBusy = _isLoading || _isGoogleLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFF6EFE6), // Warm Rice Paper Sky
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 390),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // =========================================================
                    // 🏰 1. ROOF & CHIMNEY & SLEEPING CAT (หลังคาจั่วและแมวขี้เซา)
                    // =========================================================
                    SizedBox(
                      height: 80,
                      width: 320,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.bottomCenter,
                        children: [
                          // 💨 ปล่องควันพ่นไออุ่น
                          Positioned(
                            right: 45,
                            bottom: 35,
                            child: AnimatedBuilder(
                              animation: _smokePuffAnim,
                              builder: (context, child) {
                                return Transform.translate(
                                  offset: Offset(0, _smokePuffAnim.value),
                                  child: child,
                                );
                              },
                              child: const Text('☁️', style: TextStyle(fontSize: 18)),
                            ),
                          ),
                          // 🧱 ปล่องควันหิน
                          Positioned(
                            right: 48,
                            bottom: 12,
                            child: Container(
                              width: 22,
                              height: 32,
                              decoration: BoxDecoration(
                                color: const Color(0xFF9E8B79),
                                border: Border.all(color: const Color(0xFF594A42), width: 2),
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                              ),
                            ),
                          ),
                          // 🏡 หลังคาจั่วกระเบื้องส้มดินเผา (Terracotta Roof)
                          Positioned(
                            bottom: 0,
                            child: Container(
                              width: 300,
                              height: 48,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE07A5F),
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(48)),
                                border: Border.all(color: const Color(0xFF594A42), width: 2.5),
                                boxShadow: const [
                                  BoxShadow(color: Color(0xFF594A42), offset: Offset(0, 3)),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: List.generate(
                                  5,
                                  (index) => Container(
                                    width: 18,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF4A261).withValues(alpha: 0.5),
                                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // 🐱 แมวน้อยนอนกลิ้งอยู่บนสันหลังคา
                          Positioned(
                            top: 4,
                            left: 80,
                            child: AnimatedBuilder(
                              animation: _catBreatheAnim,
                              builder: (context, child) {
                                return Transform.translate(
                                  offset: Offset(0, _catBreatheAnim.value),
                                  child: child,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: const Color(0xFF594A42), width: 1.5),
                                  boxShadow: const [
                                    BoxShadow(color: Color(0xFF594A42), offset: Offset(0, 2)),
                                  ],
                                ),
                                child: const Text('(=^･ω･^=) 💤', style: TextStyle(fontSize: 12)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // =========================================================
                    // 🏰 2. CASTLE MAIN TOWER (ตัวปราสาทหลัก: หน้าต่าง & ป้าย & บานประตู)
                    // =========================================================
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFDF8), // Ivory Castle Stone
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(24),
                          bottom: Radius.circular(32),
                        ),
                        border: Border.all(color: const Color(0xFF594A42), width: 2.5),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0xFF594A42),
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 🪟 หอคอยชั้นบน: หน้าต่างบานกลม & ป้ายชื่อปราสาท
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF1C5),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFF594A42), width: 2),
                                  boxShadow: const [BoxShadow(color: Color(0xFF594A42), offset: Offset(0, 2))],
                                ),
                                alignment: Alignment.center,
                                child: const Text('🐱', style: TextStyle(fontSize: 26)),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Master Activity',
                                    style: GoogleFonts.prompt(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF3D405B),
                                      height: 1.1,
                                    ),
                                  ),
                                  Text(
                                    'ปราสาทบันทึกกิจกรรมประจำวัน 🍵',
                                    style: GoogleFonts.prompt(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF8D99AE),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // 🪵 คานระเบียงไม้: สลับโหมด เข้าสู่ระบบ / สมัครใหม่
                          Container(
                            height: 42,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFE6D8),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFF594A42), width: 1.5),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: isBusy ? null : () => setState(() => _isSignUpMode = false),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      decoration: BoxDecoration(
                                        color: !_isSignUpMode ? Colors.white : Colors.transparent,
                                        borderRadius: BorderRadius.circular(12),
                                        border: !_isSignUpMode
                                            ? Border.all(color: const Color(0xFF594A42), width: 1.5)
                                            : null,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        'เข้าสู่ระบบ',
                                        style: GoogleFonts.prompt(
                                          fontSize: 13,
                                          fontWeight: !_isSignUpMode ? FontWeight.w700 : FontWeight.w500,
                                          color: const Color(0xFF594A42),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: isBusy ? null : () => setState(() => _isSignUpMode = true),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      decoration: BoxDecoration(
                                        color: _isSignUpMode ? Colors.white : Colors.transparent,
                                        borderRadius: BorderRadius.circular(12),
                                        border: _isSignUpMode
                                            ? Border.all(color: const Color(0xFF594A42), width: 1.5)
                                            : null,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        'สมัครสมาชิก',
                                        style: GoogleFonts.prompt(
                                          fontSize: 13,
                                          fontWeight: _isSignUpMode ? FontWeight.w700 : FontWeight.w500,
                                          color: const Color(0xFF594A42),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // 🛡️ ป้ายเกียรติยศแขวน: Google Sign-In Banner
                          GestureDetector(
                            onTap: isBusy ? null : _handleGoogleSignIn,
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFF594A42), width: 2),
                                boxShadow: const [
                                  BoxShadow(color: Color(0xFF594A42), offset: Offset(0, 3)),
                                ],
                              ),
                              child: _isGoogleLoading
                                  ? const Center(
                                      child: SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF594A42)),
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Image.network(
                                          'https://www.gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg',
                                          width: 18,
                                          height: 18,
                                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.g_mobiledata, size: 22),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'ดำเนินการต่อด้วย Google',
                                          style: GoogleFonts.prompt(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF594A42),
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),

                          const SizedBox(height: 14),
                          Row(
                            children: [
                              const Expanded(child: Divider(color: Color(0xFFE5DDD3), thickness: 1.5)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  'หรือไขกุญแจด้วยอีเมล',
                                  style: GoogleFonts.prompt(fontSize: 11, color: const Color(0xFF8D99AE)),
                                ),
                              ),
                              const Expanded(child: Divider(color: Color(0xFFE5DDD3), thickness: 1.5)),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // =====================================================
                          // 🪟 3. CASTLE WINDOW INPUTS (หน้าต่างไม้เรืองแสงอุ่น)
                          // =====================================================
                          // ✉️ หน้าต่างชั้นบน: อีเมล
                          _buildWindowInput(
                            label: 'หน้าต่างที่ 1: อีเมลผู้ดูแล',
                            controller: _emailController,
                            focusNode: _emailFocus,
                            hintText: 'cat@masteractivity.app',
                            icon: Icons.mail_outline_rounded,
                            keyboardType: TextInputType.emailAddress,
                            isBusy: isBusy,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'กรุณาใส่อีเมล';
                              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v.trim())) {
                                return 'รูปแบบอีเมลไม่ถูกต้อง';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),

                          // 🔒 หน้าต่างชั้นล่าง: รหัสผ่าน (มีสลับตาดูรหัส)
                          _buildWindowInput(
                            label: 'หน้าต่างที่ 2: รหัสผ่านความปลอดภัย',
                            controller: _passwordController,
                            focusNode: _passwordFocus,
                            hintText: 'อย่างน้อย 6 ตัวอักษร',
                            icon: Icons.lock_outline_rounded,
                            obscureText: _obscurePassword,
                            isBusy: isBusy,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                color: const Color(0xFF8C7A6B),
                                size: 18,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'กรุณาใส่รหัสผ่าน';
                              if (v.trim().length < 6) return 'รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร';
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // =====================================================
                          // 🚪 4. THE GRAND CASTLE GATE (ประตูใหญ่ปราสาท = ปุ่มกดยืนยัน)
                          // =========================================================
                          GestureDetector(
                            onTapDown: (_) => setState(() => _isDoorPressed = true),
                            onTapUp: (_) {
                              setState(() => _isDoorPressed = false);
                              if (!isBusy) _handleSubmit();
                            },
                            onTapCancel: () => setState(() => _isDoorPressed = false),
                            child: AnimatedScale(
                              scale: _isDoorPressed ? 0.95 : 1.0,
                              duration: const Duration(milliseconds: 120),
                              curve: Curves.easeOutBack,
                              child: Container(
                                height: 60,
                                decoration: BoxDecoration(
                                  // ประตูไม้บานโค้งใหญ่
                                  color: const Color(0xFFC39363),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(28),
                                    bottom: Radius.circular(14),
                                  ),
                                  border: Border.all(color: const Color(0xFF594A42), width: 2.5),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF594A42),
                                      offset: Offset(0, _isDoorPressed ? 1 : 4),
                                    ),
                                  ],
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // 🪵 ลายไม้แนวตั้งของบานประตู
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: List.generate(
                                        4,
                                        (i) => Container(
                                          width: 1.5,
                                          height: 48,
                                          color: const Color(0xFF996C42).withValues(alpha: 0.6),
                                        ),
                                      ),
                                    ),
                                    // 🐾 หมุดทองเหลืองเคาะประตู & ข้อความ
                                    if (_isLoading)
                                      const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                                      )
                                    else
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Text('🚪', style: TextStyle(fontSize: 20)),
                                          const SizedBox(width: 8),
                                          Text(
                                            _isSignUpMode ? 'เปิดประตูสร้างบัญชี ✨' : 'ผลักประตูเข้าปราสาท 🐾',
                                            style: GoogleFonts.prompt(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                              shadows: const [
                                                Shadow(color: Color(0xFF594A42), offset: Offset(1, 1), blurRadius: 1),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // =========================================================
                    // 📜 5. LEGAL FOOTER (เงื่อนไขและนโยบายความเป็นส่วนตัว)
                    // =========================================================
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text.rich(
                        TextSpan(
                          text: 'การเข้าสู่ระบบถือว่าคุณยอมรับ ',
                          style: GoogleFonts.prompt(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF8C7767),
                            height: 1.4,
                          ),
                          children: [
                            TextSpan(
                              text: 'เงื่อนไขการให้บริการ',
                              style: GoogleFonts.prompt(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFB3583F),
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            const TextSpan(text: ' และ '),
                            TextSpan(
                              text: 'นโยบายความเป็นส่วนตัว',
                              style: GoogleFonts.prompt(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFB3583F),
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 🪟 Helper Widget: บานหน้าต่างไม้เรืองแสง (Arched Window Textfield)
  Widget _buildWindowInput({
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hintText,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    required bool isBusy,
    required String? Function(String?) validator,
  }) {
    final bool isFocused = focusNode.hasFocus;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 4),
          child: Text(
            label,
            style: GoogleFonts.prompt(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF594A42),
            ),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            // แสงตะเกียงเรืองรองเมื่อโฟกัสหน้าต่าง
            color: isFocused ? const Color(0xFFFFFDF0) : const Color(0xFFFAF6EE),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(16),
              bottom: Radius.circular(10),
            ),
            border: Border.all(
              color: isFocused ? const Color(0xFFE07A5F) : const Color(0xFF594A42),
              width: isFocused ? 2.0 : 1.5,
            ),
            boxShadow: isFocused
                ? [
                    BoxShadow(
                      color: const Color(0xFFF4A261).withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: TextFormField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: keyboardType,
            obscureText: obscureText,
            enabled: !isBusy,
            style: GoogleFonts.prompt(fontSize: 13.5, color: const Color(0xFF3D405B), fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: GoogleFonts.prompt(fontSize: 12.5, color: const Color(0xFFA59D93)),
              prefixIcon: Icon(icon, color: isFocused ? const Color(0xFFE07A5F) : const Color(0xFF8C7A6B), size: 18),
              suffixIcon: suffixIcon,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: InputBorder.none,
              errorStyle: GoogleFonts.prompt(fontSize: 11, color: const Color(0xFFD64545)),
            ),
            validator: validator,
          ),
        ),
      ],
    );
  }
}
