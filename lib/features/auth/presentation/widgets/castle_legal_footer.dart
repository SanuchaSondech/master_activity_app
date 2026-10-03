import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/extensions/theme_context_x.dart';

/// 📜 Lego Component: Castle Legal Footer
/// Renders terms of service and privacy policy with clickable interactive links.
class CastleLegalFooter extends StatelessWidget {
  final Color linkColor;
  final VoidCallback onTermsTap;
  final VoidCallback onPrivacyTap;

  const CastleLegalFooter({
    super.key,
    required this.linkColor,
    required this.onTermsTap,
    required this.onPrivacyTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: GoogleFonts.prompt(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: context.palette.woodMuted,
            height: 1.5,
          ),
          children: [
            const TextSpan(text: 'การเข้าสู่ระบบถือว่าคุณยอมรับ '),
            WidgetSpan(
              child: GestureDetector(
                onTap: onTermsTap,
                child: Text(
                  'เงื่อนไขการให้บริการ',
                  style: GoogleFonts.prompt(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: linkColor,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
            const TextSpan(text: ' และ '),
            WidgetSpan(
              child: GestureDetector(
                onTap: onPrivacyTap,
                child: Text(
                  'นโยบายความเป็นส่วนตัว',
                  style: GoogleFonts.prompt(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: linkColor,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
