import 'package:flutter/material.dart';
import '../../../theme/base/app_theme_colors_extension.dart';

/// 📭 หน้าต้อนรับเมื่อกระดาน Focus ว่างเปล่า (Empty State)
class FocusCanvasEmptyState extends StatelessWidget {
  const FocusCanvasEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Center(
      child: IgnorePointer(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.draw_outlined,
              size: 32,
              color: colors.textMuted.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 8),
            Text(
              'กระดานโฟกัสว่างเปล่า',
              style: TextStyle(
                fontFamily: 'Prompt',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'เลือกเครื่องเขียนจากถาดด้านล่างเพื่อตกแต่งกระดาน',
              style: TextStyle(
                fontFamily: 'Prompt',
                fontSize: 11,
                color: colors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
