import 'package:flutter/material.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import 'castle_auth_form.dart';
import 'castle_cat_mascot.dart';
import 'castle_cottage_body.dart';
import 'castle_door_section.dart';
import 'castle_foundation_stones.dart';
import 'castle_legal_footer.dart';
import 'castle_roof_section.dart';

/// 🏰 Castle Auth Decorative & Structural Layout
/// รวมโครงสร้างฉากปราสาท ปล่องไฟ หลังคา แมว และฟอร์มกรอกข้อมูล
/// สกัดออกมาจาก LoginView ตาม Phase 2 Task 2.3.1
class CastleAuthLayout extends StatelessWidget {
  final Color? primary;
  final Color? dark;
  final Color? catFur;
  final Color? catInnerEar;
  final Color? catStripe;
  final Color? catBlush;
  final Color? catNose;
  final Color? catEye;
  final Animation<double> smokePuffAnim;
  final Animation<double> lanternSwayAnim;
  final int catState;
  final int prevCatState;
  final Animation<double> catBreatheAnim;
  final Animation<double> catJumpAnim;
  final Animation<double>? catTailAnim;
  final AnimationController blinkAnim;
  final Animation<double> pawTransitionAnim;
  final VoidCallback onCatTapped;
  final GlobalKey<FormState> formKey;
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
  final VoidCallback onTermsTap;
  final VoidCallback onPrivacyTap;

  const CastleAuthLayout({
    super.key,
    this.primary,
    this.dark,
    this.catFur,
    this.catInnerEar,
    this.catStripe,
    this.catBlush,
    this.catNose,
    this.catEye,
    required this.smokePuffAnim,
    required this.lanternSwayAnim,
    required this.catState,
    required this.prevCatState,
    required this.catBreatheAnim,
    required this.catJumpAnim,
    this.catTailAnim,
    required this.blinkAnim,
    required this.pawTransitionAnim,
    required this.onCatTapped,
    required this.formKey,
    required this.isSignUp,
    required this.isLoading,
    required this.isResetPasswordLoading,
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
    required this.onTermsTap,
    required this.onPrivacyTap,
  });

  @override
  Widget build(BuildContext context) {
    final currentPrimary = primary ?? context.palette.castleRoof;
    final currentDark = dark ?? context.palette.castleRoofDark;

    return RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 🏡 LEGO 1: Gable Roof, Chimney & Peekaboo Cat Mascot
          CastleRoofSection(
            roofColor: currentPrimary,
            shingleColor: currentDark,
            smokePuffAnim: smokePuffAnim,
            catMascot: CastleCatMascotWidget(
              primaryColor: currentPrimary,
              catFur: catFur,
              catInnerEar: catInnerEar,
              catStripe: catStripe,
              catBlush: catBlush,
              catNose: catNose,
              catEye: catEye,
              catState: catState,
              prevCatState: prevCatState,
              breatheAnim: catBreatheAnim,
              blinkAnim: blinkAnim,
              pawTransitionAnim: pawTransitionAnim,
              jumpAnim: catJumpAnim,
              tailAnim: catTailAnim,
              onCatTapped: onCatTapped,
            ),
          ),

          // 🏰 LEGO 2: Cottage Body with Timber Posts, Ivy, Lantern, Form & Door
          Transform.translate(
            offset: const Offset(0, -6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CastleCottageBody(
                  lanternSwayAnim: lanternSwayAnim,
                  form: CastleAuthForm(
                    formKey: formKey,
                    primary: currentPrimary,
                    dark: currentDark,
                    isSignUp: isSignUp,
                    isLoading: isLoading,
                    isResetPasswordLoading: isResetPasswordLoading,
                    emailController: emailController,
                    emailFocus: emailFocus,
                    passwordController: passwordController,
                    passwordFocus: passwordFocus,
                    isPasswordHidden: isPasswordHidden,
                    onSwitchMode: onSwitchMode,
                    onSubmitGoogle: onSubmitGoogle,
                    onForgotPassword: onForgotPassword,
                    onTogglePasswordEye: onTogglePasswordEye,
                    onSubmitDoor: onSubmitDoor,
                    onClearEmail: onClearEmail,
                  ),
                  door: CastleDoorSection(
                    primary: currentPrimary,
                    dark: currentDark,
                    isSignUp: isSignUp,
                    isLoading: isLoading,
                    onSubmit: onSubmitDoor,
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
            onTermsTap: onTermsTap,
            onPrivacyTap: onPrivacyTap,
          ),
        ],
      ),
    );
  }
}
