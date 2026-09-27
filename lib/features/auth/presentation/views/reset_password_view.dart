import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/castle_theme.dart';
import '../providers/auth_state_provider.dart';
import '../widgets/castle_cat_mascot.dart';
import '../widgets/castle_foundation_stones.dart';
import '../widgets/castle_roof_section.dart';
import '../widgets/painters/cottage_decor_painters.dart';

/// 🗝️ Cozy Storybook Reset Password Screen
/// Presented automatically when user arrives from a Supabase Password Recovery link.
class ResetPasswordView extends ConsumerStatefulWidget {
  const ResetPasswordView({super.key});

  @override
  ConsumerState<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends ConsumerState<ResetPasswordView>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  bool _isPasswordHidden = true;
  bool _isConfirmPasswordHidden = true;
  bool _isLoading = false;

  late final AnimationController _idleAnimController;
  late final Animation<double> _catBreatheAnim;
  late final Animation<double> _smokePuffAnim;
  late final Animation<double> _lanternSwayAnim;

  @override
  void initState() {
    super.initState();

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
  }

  @override
  void dispose() {
    _idleAnimController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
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
        duration: const Duration(milliseconds: 2500),
      ),
    );
  }

  Future<void> _handleSavePassword() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.heavyImpact();
      return;
    }

    final newPass = _passwordController.text.trim();
    final confirmPass = _confirmPasswordController.text.trim();

    if (newPass != confirmPass) {
      HapticFeedback.heavyImpact();
      _showCozyToast('รหัสผ่านทั้งสองช่องไม่ตรงกัน');
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    try {
      final authRepo = ref.read(authRepositoryProvider);
      final error = await authRepo.updatePassword(newPass);

      if (error == null) {
        // อัปเดตสำเร็จ ➔ ปิด recovery flow
        ref.read(isPasswordRecoveryFlowProvider.notifier).state = false;
        _showCozyToast('ตั้งรหัสผ่านใหม่เรียบร้อยแล้ว ยินดีต้อนรับกลับบ้าน 🎉');
      } else {
        _showCozyToast(error);
      }
    } catch (e) {
      _showCozyToast('เกิดข้อผิดพลาด: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleSkip() {
    HapticFeedback.lightImpact();
    ref.read(isPasswordRecoveryFlowProvider.notifier).state = false;
    _showCozyToast('เข้าสู่ระบบต่อด้วยรหัสผ่านเดิม');
  }

  static OutlineInputBorder _fieldBorder(Color color, [double width = 2.0]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget _buildFieldHeader(String label) {
    return Row(
      children: [
        const FaIcon(FontAwesomeIcons.lock, size: 11, color: AppColors.woodDark),
        const SizedBox(width: 5),
        Text(
          label,
          style: GoogleFonts.prompt(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.woodDark,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const atmosphere = CastleAtmosphereTheme.terracotta;

    return Scaffold(
      backgroundColor: atmosphere.background,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.opaque,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340),
                child: RepaintBoundary(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 🏡 LEGO 1: Gable Roof & Cat Mascot looking down
                      CastleRoofSection(
                        atmosphere: atmosphere,
                        smokePuffAnim: _smokePuffAnim,
                        catMascot: CastleCatMascotWidget(
                          atmosphere: atmosphere,
                          catState: 3, // Looking down with care
                          prevCatState: 0,
                          breatheAnim: _catBreatheAnim,
                          blinkAnim: const AlwaysStoppedAnimation(0.0),
                          pawTransitionAnim: const AlwaysStoppedAnimation(1.0),
                          jumpAnim: const AlwaysStoppedAnimation(0.0),
                        ),
                      ),

                      // 🏰 LEGO 2: Cottage Body & Reset Form
                      Transform.translate(
                        offset: const Offset(0, -6),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 316,
                              decoration: const BoxDecoration(
                                color: AppColors.wallPaper,
                                border: Border(
                                  left: BorderSide(color: AppColors.woodDark, width: 3.5),
                                  right: BorderSide(color: AppColors.woodDark, width: 3.5),
                                ),
                              ),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  // Left Timber Beam
                                  Positioned(
                                    top: 0,
                                    bottom: 0,
                                    left: 0,
                                    child: Container(
                                      width: 10,
                                      decoration: const BoxDecoration(
                                        border: Border(
                                          right: BorderSide(color: AppColors.woodDark, width: 2),
                                        ),
                                      ),
                                      child: const CustomPaint(painter: TimberPlankPainter()),
                                    ),
                                  ),

                                  // Right Timber Beam
                                  Positioned(
                                    top: 0,
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      width: 10,
                                      decoration: const BoxDecoration(
                                        border: Border(
                                          left: BorderSide(color: AppColors.woodDark, width: 2),
                                        ),
                                      ),
                                      child: const CustomPaint(painter: TimberPlankPainter()),
                                    ),
                                  ),

                                  // Ivy Vines
                                  const Positioned(
                                    top: 8,
                                    left: 1,
                                    child: CustomPaint(
                                      size: Size(14, 90),
                                      painter: IvyVinesPainter(),
                                    ),
                                  ),

                                  // Lantern
                                  Positioned(
                                    top: 24,
                                    right: 11,
                                    child: RepaintBoundary(
                                      child: AnimatedBuilder(
                                        animation: _lanternSwayAnim,
                                        builder: (context, _) {
                                          return Transform.rotate(
                                            angle: _lanternSwayAnim.value,
                                            alignment: Alignment.topCenter,
                                            child: const CustomPaint(
                                              size: Size(20, 38),
                                              painter: HangingLanternPainter(
                                                woodDark: AppColors.woodDark,
                                                woodFrame: AppColors.woodFrame,
                                                glassColor: AppColors.butterToast,
                                                glowColor: AppColors.brassGold,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),

                                  // Core Form
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 20,
                                      right: 20,
                                      top: 16,
                                      bottom: 18,
                                    ),
                                    child: Form(
                                      key: _formKey,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          Text(
                                            'ตั้งรหัสผ่านใหม่ 🗝️',
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.fredoka(
                                              fontSize: 22,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.woodDark,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            'ระบุรหัสผ่านใหม่เพื่อความปลอดภัยของบ้านคุณ',
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.prompt(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xFF8C7767),
                                            ),
                                          ),

                                          const SizedBox(height: 14),

                                          // New Password
                                          _buildFieldHeader('รหัสผ่านใหม่'),
                                          const SizedBox(height: 4),
                                          TextFormField(
                                            controller: _passwordController,
                                            focusNode: _passwordFocus,
                                            obscureText: _isPasswordHidden,
                                            textInputAction: TextInputAction.next,
                                            onFieldSubmitted: (_) =>
                                                _confirmPasswordFocus.requestFocus(),
                                            style: GoogleFonts.prompt(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.woodDark,
                                            ),
                                            decoration: InputDecoration(
                                              isDense: true,
                                              filled: true,
                                              fillColor: Colors.white,
                                              contentPadding: const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 10,
                                              ),
                                              hintText: 'อย่างน้อย 6 ตัวอักษร',
                                              hintStyle: GoogleFonts.prompt(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w400,
                                                color: const Color(0xFFB5A89B),
                                              ),
                                              prefixIcon: const Padding(
                                                padding: EdgeInsets.only(left: 10, right: 8),
                                                child: FaIcon(
                                                  FontAwesomeIcons.lock,
                                                  size: 13.5,
                                                  color: Color(0xFF9C8573),
                                                ),
                                              ),
                                              prefixIconConstraints:
                                                  const BoxConstraints(minWidth: 32, minHeight: 32),
                                              suffixIcon: IconButton(
                                                icon: FaIcon(
                                                  _isPasswordHidden
                                                      ? FontAwesomeIcons.eye
                                                      : FontAwesomeIcons.eyeSlash,
                                                  size: 14,
                                                  color: const Color(0xFF9C8573),
                                                ),
                                                onPressed: () => setState(
                                                  () => _isPasswordHidden = !_isPasswordHidden,
                                                ),
                                              ),
                                              suffixIconConstraints:
                                                  const BoxConstraints(minWidth: 32, minHeight: 32),
                                              enabledBorder: _fieldBorder(AppColors.woodDark, 2.0),
                                              focusedBorder:
                                                  _fieldBorder(atmosphere.primary, 2.2),
                                              errorBorder:
                                                  _fieldBorder(const Color(0xFFE63946), 2.0),
                                              focusedErrorBorder:
                                                  _fieldBorder(const Color(0xFFE63946), 2.2),
                                            ),
                                            validator: (val) {
                                              if (val == null || val.trim().isEmpty) {
                                                return 'กรุณากรอกรหัสผ่านใหม่';
                                              }
                                              if (val.trim().length < 6) {
                                                return 'รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร';
                                              }
                                              return null;
                                            },
                                          ),

                                          const SizedBox(height: 10),

                                          // Confirm Password
                                          _buildFieldHeader('ยืนยันรหัสผ่านใหม่อีกครั้ง'),
                                          const SizedBox(height: 4),
                                          TextFormField(
                                            controller: _confirmPasswordController,
                                            focusNode: _confirmPasswordFocus,
                                            obscureText: _isConfirmPasswordHidden,
                                            textInputAction: TextInputAction.done,
                                            onFieldSubmitted: (_) => _handleSavePassword(),
                                            style: GoogleFonts.prompt(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.woodDark,
                                            ),
                                            decoration: InputDecoration(
                                              isDense: true,
                                              filled: true,
                                              fillColor: Colors.white,
                                              contentPadding: const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 10,
                                              ),
                                              hintText: 'พิมพ์รหัสผ่านซ้ำอีกครั้ง',
                                              hintStyle: GoogleFonts.prompt(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w400,
                                                color: const Color(0xFFB5A89B),
                                              ),
                                              prefixIcon: const Padding(
                                                padding: EdgeInsets.only(left: 10, right: 8),
                                                child: FaIcon(
                                                  FontAwesomeIcons.lock,
                                                  size: 13.5,
                                                  color: Color(0xFF9C8573),
                                                ),
                                              ),
                                              prefixIconConstraints:
                                                  const BoxConstraints(minWidth: 32, minHeight: 32),
                                              suffixIcon: IconButton(
                                                icon: FaIcon(
                                                  _isConfirmPasswordHidden
                                                      ? FontAwesomeIcons.eye
                                                      : FontAwesomeIcons.eyeSlash,
                                                  size: 14,
                                                  color: const Color(0xFF9C8573),
                                                ),
                                                onPressed: () => setState(
                                                  () => _isConfirmPasswordHidden =
                                                      !_isConfirmPasswordHidden,
                                                ),
                                              ),
                                              suffixIconConstraints:
                                                  const BoxConstraints(minWidth: 32, minHeight: 32),
                                              enabledBorder: _fieldBorder(AppColors.woodDark, 2.0),
                                              focusedBorder:
                                                  _fieldBorder(atmosphere.primary, 2.2),
                                              errorBorder:
                                                  _fieldBorder(const Color(0xFFE63946), 2.0),
                                              focusedErrorBorder:
                                                  _fieldBorder(const Color(0xFFE63946), 2.2),
                                            ),
                                            validator: (val) {
                                              if (val == null || val.trim().isEmpty) {
                                                return 'กรุณากรอกยืนยันรหัสผ่าน';
                                              }
                                              if (val.trim() != _passwordController.text.trim()) {
                                                return 'รหัสผ่านทั้งสองช่องไม่ตรงกัน';
                                              }
                                              return null;
                                            },
                                          ),

                                          const SizedBox(height: 16),

                                          // Save Button
                                          ElevatedButton(
                                            onPressed: _isLoading ? null : _handleSavePassword,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.woodWarm,
                                              foregroundColor: AppColors.woodDark,
                                              elevation: 3,
                                              padding: const EdgeInsets.symmetric(vertical: 11),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(14),
                                                side: const BorderSide(
                                                  color: AppColors.woodDark,
                                                  width: 2,
                                                ),
                                              ),
                                            ),
                                            child: _isLoading
                                                ? const SizedBox(
                                                    width: 20,
                                                    height: 20,
                                                    child: CircularProgressIndicator(
                                                      strokeWidth: 2.5,
                                                      valueColor: AlwaysStoppedAnimation<Color>(
                                                        AppColors.woodDark,
                                                      ),
                                                    ),
                                                  )
                                                : Row(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      const FaIcon(
                                                        FontAwesomeIcons.key,
                                                        size: 14,
                                                        color: AppColors.woodDark,
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        'บันทึกรหัสผ่านใหม่',
                                                        style: GoogleFonts.prompt(
                                                          fontSize: 13.5,
                                                          fontWeight: FontWeight.w800,
                                                          color: AppColors.woodDark,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                          ),

                                          const SizedBox(height: 8),

                                          // Skip / Cancel
                                          TextButton(
                                            onPressed: _isLoading ? null : _handleSkip,
                                            child: Text(
                                              'ข้ามไปก่อน เข้าสู่ระบบด้วยรหัสผ่านเดิม',
                                              style: GoogleFonts.prompt(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: const Color(0xFF9C8573),
                                                decoration: TextDecoration.underline,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Foundation Stones
                            const CastleFoundationStones(),
                          ],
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
    );
  }
}
