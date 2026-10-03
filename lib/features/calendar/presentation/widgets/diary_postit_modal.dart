import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../../../../core/utils/app_assets.dart';
import '../../../../core/utils/calendar_matrix_helper.dart';
import '../../../../core/widgets/motion/motion.dart';

/// Modal แสดงโพสต์อิท (Post-it) และไดอารี่บันทึกเรื่องราว (Diary Note) ประจำวัน
class DiaryPostitModal extends StatelessWidget {
  final DateTime date;

  const DiaryPostitModal({
    super.key,
    required this.date,
  });

  /// ฟังก์ชันเปิด Modal โพสต์อิทและไดอารี่จากจุดกดจริง (Origin-Aware Morphing)
  static Future<void> show(
    BuildContext context, {
    required DateTime date,
    Rect? sourceRect,
  }) {
    final screenSize = MediaQuery.of(context).size;
    final fallbackRect = Rect.fromCenter(
      center: Offset(screenSize.width / 2, screenSize.height / 2),
      width: 120,
      height: 120,
    );
    final originRect = sourceRect ?? fallbackRect;

    return Navigator.of(context).push(
      CozyMorphModalRoute<void>(
        sourceRect: originRect,
        targetHeight: 380.0,
        builder: (ctx) => DiaryPostitModal(date: date),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final String thaiDayName = CalendarMatrixHelper.thaiWeekdaysShort[date.weekday % 7];
    final String thaiMonth = CalendarMatrixHelper.thaiMonths[date.month - 1];
    final int thaiYear = date.year + 543;
    final String formattedDate = 'วัน$thaiDayNameที่ ${date.day} $thaiMonth $thaiYear';

    return Container(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.border, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: colors.woodDark.withValues(alpha: 0.20),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // 🪵 แถบหัวด้านบน
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'บันทึก & โพสต์อิท',
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      formattedDate,
                      style: TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 24),
                  color: colors.textSecondary,
                ),
              ],
            ),
          ),

          Divider(height: 1, color: colors.border),

          // 📜 เนื้อหาภายใน (โพสต์อิท + ไดอารี่)
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // =========================================================
                  // 📌 1. ส่วนโพสต์อิทแปะไว้ (Sticky Post-it Notes)
                  // =========================================================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'โพสต์อิทโน้ตเตือนใจ',
                        style: TextStyle(
                          fontFamily: 'Prompt',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: const Text('แปะโน้ต', style: TextStyle(fontFamily: 'Prompt', fontSize: 12)),
                        style: TextButton.styleFrom(
                          foregroundColor: colors.primary,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // 📝 การ์ดโพสต์อิทสีเหลืองพาสเทลพร้อมหมุดปัก
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.postitYellow, // สีเหลืองโพสต์อิท
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: colors.woodDark.withValues(alpha: 0.10),
                              blurRadius: 8,
                              offset: const Offset(2, 4),
                            ),
                          ],
                          border: Border.all(color: colors.postitYellowBorder, width: 1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '💡 อย่าลืมรดน้ำต้นไม้ตอนเช้า & ซื้ออาหารแมว 🌿🐱',
                              style: TextStyle(
                                fontFamily: 'Prompt',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: colors.postitYellowText,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '• ตรวจสอบกำหนดส่งโปรเจกต์ Master Calendar\n• ดื่มน้ำให้ครบ 2 ลิตร',
                              style: TextStyle(
                                fontFamily: 'Prompt',
                                fontSize: 12,
                                color: colors.postitYellowText,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 📍 หมุดปักกระดาษตรงกลางด้านบน
                      Positioned(
                        top: -8,
                        left: 20,
                        child: SvgPicture.asset(
                          AppAssets.marker.pin,
                          width: 18,
                          height: 18,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // =========================================================
                  // 📖 2. ส่วนไดอารี่บันทึกเรื่องราว (Diary Story Log)
                  // =========================================================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ไดอารี่ประจำวัน',
                        style: TextStyle(
                          fontFamily: 'Prompt',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: colors.secondary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('อารมณ์: ', style: TextStyle(fontFamily: 'Prompt', fontSize: 11, color: colors.secondary)),
                            Text('😊 สดใส', style: TextStyle(fontFamily: 'Prompt', fontSize: 11, fontWeight: FontWeight.bold, color: colors.secondary)),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // 📓 การ์ดสมุดไดอารี่กระดาษถนอมสายตา
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: colors.border, width: 1.2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.auto_stories_rounded, size: 18, color: colors.brassGold),
                            const SizedBox(width: 6),
                            Text(
                              'เรื่องราววันนี้...',
                              style: TextStyle(
                                fontFamily: 'Prompt',
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'วันนี้ได้เริ่มปรับปรุงระบบ UI แบบใหม่ เป็น Single-Screen ไม่มี scroll bar กวนใจ ใช้งานด้วยท่าทางแตะและแตะค้างได้อย่างเพลิดเพลิน รู้สึกตื่นเต้นกับดีไซน์ใหม่มาก!',
                          style: TextStyle(
                            fontFamily: 'Prompt',
                            fontSize: 12.5,
                            color: colors.textMuted,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'บันทึกเมื่อ 21:45 น.',
                            style: TextStyle(
                              fontFamily: 'Prompt',
                              fontSize: 10,
                              color: colors.textSecondary.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}