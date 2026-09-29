import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/app_colors.dart';
import 'painters/cottage_decor_painters.dart';

/// 📝 Lego Component: Castle Auth Form
/// Includes Brand title, Storybook Jelly mode switch tabs, Google OAuth button,
/// and cozy validated inputs for email and password.
class CastleAuthForm extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Color primary;
  final Color dark;
  final bool isSignUp;
  final bool isLoading;
  final bool isResetPasswordLoading;
  final TextEditingController emailController;
  final FocusNode emailFocus;
  final TextEditingController passwordController;
  final FocusNode passwordFocus;
  final bool isPasswordHidden;
  final ValueChanged<bool> onSwitchMode;
  final VoidCallback onSubmitGoogle;
  final VoidCallback onForgotPassword;
  final VoidCallback onTogglePasswordEye;
  final VoidCallback onSubmitDoor;
  final VoidCallback onClearEmail;

  const CastleAuthForm({
    super.key,
    required this.formKey,
    required this.primary,
    required this.dark,
    required this.isSignUp,
    required this.isLoading,
    this.isResetPasswordLoading = false,
    required this.emailController,
    required this.emailFocus,
    required this.passwordController,
    required this.passwordFocus,
    required this.isPasswordHidden,
    required this.onSwitchMode,
    required this.onSubmitGoogle,
    required this.onForgotPassword,
    required this.onTogglePasswordEye,
    required this.onSubmitDoor,
    required this.onClearEmail,
  });

  @override
  State<CastleAuthForm> createState() => _CastleAuthFormState();
}

class _CastleAuthFormState extends State<CastleAuthForm> {
  bool _isGooglePressed = false;

  // 🎛️ Storybook Jelly Mode Switcher (Tactile Squash & Stretch Jelly Pill)
  Widget _buildJellySwitcher() {
    const jellyCurve = Cubic(0.34, 1.56, 0.64, 1.0);
    const jellyDuration = Duration(milliseconds: 350);

    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFEFE4D6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.woodDark, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x264A3E37),
            offset: Offset(0, 2),
            blurRadius: 0,
          ),
        ],
      ),
      padding: const EdgeInsets.all(3),
      child: Stack(
        children: [
          // Spring Bouncing Pill with Overshoot & Jelly Physics
          AnimatedAlign(
            duration: jellyDuration,
            curve: jellyCurve,
            alignment: widget.isSignUp ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1.0,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.woodDark, width: 1.8),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x2E4A3E37),
                      offset: Offset(0, 2.5),
                      blurRadius: 0,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Labels
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => widget.onSwitchMode(false),
                  child: Center(
                    child: Text(
                      'เข้าสู่ระบบ',
                      style: GoogleFonts.prompt(
                        fontSize: 13,
                        fontWeight: widget.isSignUp ? FontWeight.w600 : FontWeight.w800,
                        color: widget.isSignUp ? AppColors.woodMuted : AppColors.woodDark,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => widget.onSwitchMode(true),
                  child: Center(
                    child: Text(
                      'สมัครสมาชิกใหม่',
                      style: GoogleFonts.prompt(
                        fontSize: 13,
                        fontWeight: widget.isSignUp ? FontWeight.w800 : FontWeight.w600,
                        color: widget.isSignUp ? AppColors.woodDark : AppColors.woodMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 🛡️ Brass Google Button
  Widget _buildGoogleButton() {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isGooglePressed = true),
      onTapUp: (_) {
        setState(() => _isGooglePressed = false);
        if (!widget.isLoading) widget.onSubmitGoogle();
      },
      onTapCancel: () => setState(() => _isGooglePressed = false),
      child: Transform.translate(
        offset: Offset(0, _isGooglePressed ? 2.0 : 0.0),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.woodDark, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.woodDark,
                offset: Offset(0, _isGooglePressed ? 0.5 : 2.5),
                blurRadius: 0,
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CustomPaint(
                size: Size(18, 18),
                painter: GoogleLogoPainter(),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'ดำเนินการต่อด้วย Google',
                    style: GoogleFonts.prompt(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.woodDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🏷️ Unified Field Header (Icon + Label + Optional Trailing)
  Widget _buildFieldHeader({
    required FaIconData icon,
    required String label,
    Widget? trailing,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            FaIcon(icon, size: 11, color: AppColors.woodDark),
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
        ),
        ?trailing,
      ],
    );
  }

  // 📐 Unified Storybook Input Border Generator
  static OutlineInputBorder _fieldBorder(Color color, [double width = 2.0]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  // ✉️ Email Input (Optimized: ValueListenableBuilder isolated to suffix clear icon only)
  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldHeader(
          icon: FontAwesomeIcons.envelope,
          label: 'อีเมลของคุณ',
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: widget.emailController,
          focusNode: widget.emailFocus,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => widget.passwordFocus.requestFocus(),
          style: GoogleFonts.prompt(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.woodDark,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: widget.emailFocus.hasFocus ? const Color(0xFFFFF9E6) : Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            hintText: 'name@example.com',
            hintStyle: GoogleFonts.prompt(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: const Color(0xFFB5A89B),
            ),
            prefixIcon: const Padding(
              padding: EdgeInsets.only(left: 10, right: 8),
              child: FaIcon(FontAwesomeIcons.envelope, size: 13.5, color: Color(0xFF9C8573)),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            suffixIcon: ValueListenableBuilder<TextEditingValue>(
              valueListenable: widget.emailController,
              builder: (context, value, _) {
                if (value.text.isEmpty) return const SizedBox.shrink();
                return IconButton(
                  icon: const FaIcon(FontAwesomeIcons.circleXmark, size: 13, color: Color(0xFFC2B4A7)),
                  onPressed: widget.onClearEmail,
                );
              },
            ),
            suffixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            enabledBorder: _fieldBorder(AppColors.woodDark, 2.0),
            focusedBorder: _fieldBorder(widget.primary, 2.2),
            errorBorder: _fieldBorder(const Color(0xFFE63946), 2.0),
            focusedErrorBorder: _fieldBorder(const Color(0xFFE63946), 2.2),
          ),
          validator: (val) {
            if (val == null || val.trim().isEmpty) return 'กรุณากรอกอีเมล';
            final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
            if (!regex.hasMatch(val.trim())) return 'รูปแบบอีเมลไม่ถูกต้อง';
            return null;
          },
        ),
      ],
    );
  }

  // 🔒 Password Input with Forgot Link
  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldHeader(
          icon: FontAwesomeIcons.lock,
          label: 'รหัสผ่าน',
          trailing: !widget.isSignUp
              ? GestureDetector(
                  onTap: widget.isResetPasswordLoading ? null : widget.onForgotPassword,
                  child: widget.isResetPasswordLoading
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(
                              width: 10,
                              height: 10,
                              child: CircularProgressIndicator(
                                strokeWidth: 1.8,
                                valueColor: AlwaysStoppedAnimation<Color>(AppColors.woodDark),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'กำลังส่ง...',
                              style: GoogleFonts.prompt(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.woodDark,
                              ),
                            ),
                          ],
                        )
                      : Text(
                          'ลืมรหัสผ่าน?',
                          style: GoogleFonts.prompt(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF9C8573),
                            decoration: TextDecoration.underline,
                          ),
                        ),
                )
              : null,
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: widget.passwordController,
          focusNode: widget.passwordFocus,
          obscureText: widget.isPasswordHidden,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => widget.onSubmitDoor(),
          style: GoogleFonts.prompt(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.woodDark,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: widget.passwordFocus.hasFocus ? const Color(0xFFFFF9E6) : Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            hintText: 'รหัสผ่านของคุณ',
            hintStyle: GoogleFonts.prompt(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: const Color(0xFFB5A89B),
            ),
            prefixIcon: const Padding(
              padding: EdgeInsets.only(left: 10, right: 8),
              child: FaIcon(FontAwesomeIcons.lock, size: 13.5, color: Color(0xFF9C8573)),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            suffixIcon: IconButton(
              icon: FaIcon(
                widget.isPasswordHidden ? FontAwesomeIcons.eye : FontAwesomeIcons.eyeSlash,
                size: 14,
                color: const Color(0xFF9C8573),
              ),
              onPressed: widget.onTogglePasswordEye,
            ),
            suffixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            enabledBorder: _fieldBorder(AppColors.woodDark, 2.0),
            focusedBorder: _fieldBorder(widget.primary, 2.2),
            errorBorder: _fieldBorder(const Color(0xFFE63946), 2.0),
            focusedErrorBorder: _fieldBorder(const Color(0xFFE63946), 2.2),
          ),
          validator: (val) {
            if (val == null || val.trim().isEmpty) return 'กรุณากรอกรหัสผ่าน';
            if (val.trim().length < 6) return 'รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร';
            return null;
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // App Brand Header
          Text(
            'Master Activity',
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 23,
              fontWeight: FontWeight.w700,
              color: AppColors.woodDark,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'บันทึกกิจกรรมและปฏิทินประจำวัน',
            textAlign: TextAlign.center,
            style: GoogleFonts.prompt(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF8C7767),
            ),
          ),

          const SizedBox(height: 12),

          // 🎛️ Storybook Jelly Mode Switcher
          _buildJellySwitcher(),

          const SizedBox(height: 12),

          // 🛡️ Brass Google Button
          _buildGoogleButton(),

          const SizedBox(height: 10),

          // Clean Divider
          Row(
            children: [
              Expanded(child: Container(height: 1.5, color: const Color(0xFFE5D8CA))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'หรือใช้อีเมลและรหัสผ่าน',
                    style: GoogleFonts.prompt(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFA38F80),
                    ),
                  ),
                ),
              ),
              Expanded(child: Container(height: 1.5, color: const Color(0xFFE5D8CA))),
            ],
          ),

          const SizedBox(height: 10),

          // ✉️ Email Input
          _buildEmailField(),

          const SizedBox(height: 10),

          // 🔒 Password Input with Forgot Link
          _buildPasswordField(),
        ],
      ),
    );
  }
}
