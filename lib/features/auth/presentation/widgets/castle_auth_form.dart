import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/extensions/theme_context_x.dart';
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
    final palette = context.palette;

    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: palette.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: widget.dark, width: 2),
        boxShadow: [
          BoxShadow(
            color: widget.dark.withValues(alpha: 0.15),
            offset: const Offset(0, 2),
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
                  border: Border.all(color: widget.dark, width: 1.8),
                  boxShadow: [
                    BoxShadow(
                      color: widget.dark.withValues(alpha: 0.18),
                      offset: const Offset(0, 2.5),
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
                        color: widget.isSignUp ? widget.dark.withValues(alpha: 0.6) : widget.dark,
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
                        color: widget.isSignUp ? widget.dark : widget.dark.withValues(alpha: 0.6),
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
            border: Border.all(color: widget.dark, width: 2),
            boxShadow: [
              BoxShadow(
                color: widget.dark,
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
                      color: widget.dark,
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
            FaIcon(icon, size: 11, color: widget.dark),
            const SizedBox(width: 5),
            Text(
              label,
              style: GoogleFonts.prompt(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: widget.dark,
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
    final palette = context.palette;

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
            color: widget.dark,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: widget.emailFocus.hasFocus ? palette.inputFocusFill : Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            hintText: 'name@example.com',
            hintStyle: GoogleFonts.prompt(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: palette.textHint,
            ),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 10, right: 8),
              child: FaIcon(FontAwesomeIcons.envelope, size: 13.5, color: palette.woodMuted),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            suffixIcon: ValueListenableBuilder<TextEditingValue>(
              valueListenable: widget.emailController,
              builder: (context, value, _) {
                if (value.text.isEmpty) return const SizedBox.shrink();
                return IconButton(
                  icon: FaIcon(FontAwesomeIcons.circleXmark, size: 13, color: palette.textDisabled),
                  onPressed: widget.onClearEmail,
                );
              },
            ),
            suffixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            enabledBorder: _fieldBorder(widget.dark, 2.0),
            focusedBorder: _fieldBorder(widget.primary, 2.2),
            errorBorder: _fieldBorder(palette.error, 2.0),
            focusedErrorBorder: _fieldBorder(palette.error, 2.2),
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
    final palette = context.palette;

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
                            SizedBox(
                              width: 10,
                              height: 10,
                              child: CircularProgressIndicator(
                                strokeWidth: 1.8,
                                valueColor: AlwaysStoppedAnimation<Color>(widget.dark),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'กำลังส่ง...',
                              style: GoogleFonts.prompt(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: widget.dark,
                              ),
                            ),
                          ],
                        )
                      : Text(
                          'ลืมรหัสผ่าน?',
                          style: GoogleFonts.prompt(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: palette.woodMuted,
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
            color: widget.dark,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: widget.passwordFocus.hasFocus ? palette.inputFocusFill : Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            hintText: 'รหัสผ่านของคุณ',
            hintStyle: GoogleFonts.prompt(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: palette.textHint,
            ),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 10, right: 8),
              child: FaIcon(FontAwesomeIcons.lock, size: 13.5, color: palette.woodMuted),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            suffixIcon: IconButton(
              icon: FaIcon(
                widget.isPasswordHidden ? FontAwesomeIcons.eye : FontAwesomeIcons.eyeSlash,
                size: 14,
                color: palette.woodMuted,
              ),
              onPressed: widget.onTogglePasswordEye,
            ),
            suffixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            enabledBorder: _fieldBorder(widget.dark, 2.0),
            focusedBorder: _fieldBorder(widget.primary, 2.2),
            errorBorder: _fieldBorder(palette.error, 2.0),
            focusedErrorBorder: _fieldBorder(palette.error, 2.2),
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
    final palette = context.palette;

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
              color: widget.dark,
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
              color: palette.woodMuted,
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
              Expanded(child: Container(height: 1.5, color: palette.border)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'หรือใช้อีเมลและรหัสผ่าน',
                    style: GoogleFonts.prompt(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: palette.textHint,
                    ),
                  ),
                ),
              ),
              Expanded(child: Container(height: 1.5, color: palette.border)),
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
