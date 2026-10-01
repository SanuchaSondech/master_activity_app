import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/theme.dart';

/// ⏳ ป๊อปอัปแจ้งเตือนรายการที่กำลังพัฒนา (Coming Soon Dialog)
class ComingSoonDialog extends StatelessWidget {
  final String title;
  final String message;

  const ComingSoonDialog({
    super.key,
    this.title = 'Coming Soon',
    this.message =
        'ระบบเปลี่ยนธีมแอปพลิเคชั่นและพาเลทสีกำลังอยู่ในกระบวนการพัฒนา อดใจรอสักครู่นะครับ',
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.85,
          constraints: const BoxConstraints(maxWidth: 340),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: colors.woodDark, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: colors.woodDark.withValues(alpha: 0.35),
                offset: const Offset(0, 8),
                blurRadius: 16,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ไอคอนหีบสมบัติหรือนาฬิกาทราย
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.butterToast,
                  border: Border.all(color: colors.woodDark, width: 2),
                ),
                child: Icon(
                  Icons.construction_rounded,
                  color: colors.woodDark,
                  size: 28,
                ),
              ),
              const SizedBox(height: 14),

              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.prompt(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: colors.woodDark,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                message,
                textAlign: TextAlign.center,
                style: GoogleFonts.prompt(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.woodDark.withValues(alpha: 0.75),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: colors.woodDark, width: 1.5),
                    ),
                  ),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'เข้าใจแล้ว',
                    style: GoogleFonts.prompt(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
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
}
