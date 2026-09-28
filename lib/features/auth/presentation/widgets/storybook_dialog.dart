import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/base/app_theme_colors_extension.dart';

/// 📖 Cozy Storybook Alert & Action Dialog
/// สกัดออกมาจาก LoginView / ResetPasswordView เพื่อความเป็น Composable Reusable Dialog
class StorybookDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final VoidCallback? onConfirm;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  const StorybookDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel = 'ตกลง',
    this.onConfirm,
    this.secondaryLabel,
    this.onSecondary,
  });

  static Future<void> show({
    required BuildContext context,
    required String title,
    required String message,
    String confirmLabel = 'ตกลง',
    VoidCallback? onConfirm,
    String? secondaryLabel,
    VoidCallback? onSecondary,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => StorybookDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        onConfirm: onConfirm,
        secondaryLabel: secondaryLabel,
        onSecondary: onSecondary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: colors.butterToast,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.woodDark, width: 2.5),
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
                color: colors.woodDark,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.prompt(
                fontSize: 13.5,
                height: 1.5,
                color: colors.woodDark,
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
                        side: BorderSide(color: colors.woodDark, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        onSecondary?.call();
                      },
                      child: Text(
                        secondaryLabel!,
                        style: GoogleFonts.prompt(
                          color: colors.woodDark,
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
                      backgroundColor: colors.primary,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: colors.woodDark, width: 1.5),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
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
  }
}
