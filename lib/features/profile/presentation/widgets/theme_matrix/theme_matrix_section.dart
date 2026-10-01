import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import 'package:master_activity_app/core/utils/app_assets.dart';
import '../shared/coming_soon_dialog.dart';

/// 🎨 ส่วนเลือกธีมและพาเลทสีประจำตัว (Themes & Palettes Section)
/// ถอดรหัสเป๊ะ 1:1 จาก Prototype (.theme-section-block, .theme-capsule-row, .swatch-row):
/// - Section Headline ด้านนอก: ไอคอนจานสี (20px) + "ธีมและพาเลทสี" (16px w800 #2B1D16)
/// - แถวธีมแคปซูล (.theme-capsule-row):
///     - ธีมแมว (Active): พื้น #FCE8D5, ขอบ terracotta #D96B43 2px, ข้อความ terracotta
///     - ธีมแฮมสเตอร์ / หมา (Locked): ขอบเส้นประ (Dashed border 2px #452E1E), ไอคอนกุญแจล็อค
/// - แถวแคปซูลพาเลทสี (.swatch-row):
///     - ความสูง 26px มนขอบ 8px มี 6 แถบสีแนวตั้ง
///     - Active: ขอบ Terracotta 2px, เงากด 3D, ตราติ๊กถูกสีดำ/ขาวหมุดกลมตรงกลาง
///     - Locked: ไอคอนกุญแจวงกลมสีแดงอิฐ (#C85A3F) ตรงกลาง
class ThemeMatrixSection extends ConsumerWidget {
  const ThemeMatrixSection({super.key});

  void _showComingSoon(BuildContext context, String title, String message) {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => ComingSoonDialog(
        title: title,
        message: message,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skinsAsync = ref.watch(allThemeSkinsProvider);
    final palettesAsync = ref.watch(allColorPalettesProvider);
    final selectedSkinKey = ref.watch(selectedSkinKeyProvider);
    final selectedPaletteKey = ref.watch(selectedPaletteKeyProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. หัวเรื่องภายนอก Section Headline
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              SvgPicture.asset(
                IconAssets.paletteConst,
                width: 20,
                height: 20,
                colorFilter: const ColorFilter.mode(
                  Color(0xFF2B1D16),
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'ธีมและพาเลทสี',
                style: GoogleFonts.prompt(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF2B1D16),
                ),
              ),
            ],
          ),
        ),

        // 2. แถวแคปซูลตัวละครมาสคอต (Theme Character Capsules)
        skinsAsync.when(
          data: (skins) {
            return Row(
              children: skins.map((skin) {
                final isSelected = skin.key == selectedSkinKey;
                final isLocked = !skin.isUnlocked;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: GestureDetector(
                      onTap: () {
                        if (isLocked) {
                          _showComingSoon(
                            context,
                            'ธีม${skin.name}',
                            'สกินตัวละคร ${skin.name} กำลังอยู่ในระหว่างการขัดเกลา เตรียมพบกันเร็วๆ นี้ครับ!',
                          );
                        } else {
                          HapticFeedback.selectionClick();
                          ref
                              .read(selectedSkinKeyProvider.notifier)
                              .setSkinKey(skin.key);
                        }
                      },
                      child: Container(
                        height: 36,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFFCE8D5)
                              : const Color(0xFFFFFDF9),
                          borderRadius: BorderRadius.circular(20),
                          border: isLocked
                              ? DashedBorder(
                                  color: const Color(0xFF452E1E),
                                  width: 2.0,
                                  dashLength: 4.0,
                                  dashGap: 3.0,
                                )
                              : Border.all(
                                  color: isSelected
                                      ? const Color(0xFFD96B43)
                                      : const Color(0xFF452E1E),
                                  width: 2.0,
                                ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFF452E1E),
                              offset: Offset(0, 2.5),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              skin.mascot.icon,
                              width: 18,
                              height: 18,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                skin.name,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.prompt(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected
                                      ? const Color(0xFFD96B43)
                                      : const Color(0xFF3E2919),
                                ),
                              ),
                            ),
                            if (isLocked) ...[
                              const SizedBox(width: 3),
                              SvgPicture.asset(
                                IconAssets.lockPadlockConst,
                                width: 11,
                                height: 11,
                                colorFilter: const ColorFilter.mode(
                                  Color(0xFFC85A3F),
                                  BlendMode.srcIn,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
          loading: () => const SizedBox(height: 36),
          error: (_, _) => const SizedBox.shrink(),
        ),

        const SizedBox(height: 12),

        // 3. แถวสวอทช์พาเลทสี 6 ช่องแนวนอน (Color Palette Swatches)
        palettesAsync.when(
          data: (palettes) {
            return Row(
              children: palettes.take(4).map((palette) {
                final isSelected = palette.key == selectedPaletteKey;
                final isLocked = !palette.isUnlocked;

                // แถบสีพรีวิวจากโมเดล (ตรงตามโปรโตไทป์ 1:1)
                final swatchColors = palette.previewColors.isNotEmpty
                    ? palette.previewColors
                    : [
                        palette.light.background,
                        palette.light.primary,
                        palette.light.secondary,
                        palette.light.accent,
                        palette.light.woodDark,
                      ];

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: GestureDetector(
                      onTap: () {
                        if (isLocked) {
                          _showComingSoon(
                            context,
                            'พาเลทสี ${palette.name}',
                            'พาเลทสี ${palette.name} กำลังอยู่ในกระบวนการปรับจูนความอบอุ่น รอติดตามการอัปเดตเร็วๆ นี้ครับ!',
                          );
                        } else {
                          HapticFeedback.selectionClick();
                          ref
                              .read(selectedPaletteKeyProvider.notifier)
                              .setPaletteKey(palette.key);
                        }
                      },
                      child: Container(
                        height: 26,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFFD96B43)
                                : const Color(0xFF452E1E),
                            width: 2.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF452E1E),
                              offset: Offset(0, isSelected ? 0.5 : 2.5),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // แถบสีแนวตั้ง
                              Row(
                                children: swatchColors.map((color) {
                                  return Expanded(
                                    child: Container(color: color),
                                  );
                                }).toList(),
                              ),

                              // ตราเช็คถูกสีเข้มมีขอบขาวเมื่อเลือก
                              if (isSelected)
                                Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF452E1E),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 1.5),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.check_rounded,
                                      size: 9,
                                      color: Colors.white,
                                    ),
                                  ),
                                )
                              else if (isLocked)
                                Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFC85A3F),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: const Color(0xFFFFF5EE), width: 1.5),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x66000000),
                                        offset: Offset(0, 1.5),
                                        blurRadius: 3,
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: SvgPicture.asset(
                                      IconAssets.lockPadlockConst,
                                      width: 10,
                                      height: 10,
                                      colorFilter: const ColorFilter.mode(
                                        Colors.white,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
          loading: () => const SizedBox(height: 26),
          error: (_, _) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// ขอบเส้นประสำหรับแคปซูลที่ยังล็อกอยู่ (Custom Painter for Dashed Capsule Border)
class DashedBorder extends BoxBorder {
  final Color color;
  final double width;
  final double dashLength;
  final double dashGap;

  const DashedBorder({
    required this.color,
    this.width = 2.0,
    this.dashLength = 4.0,
    this.dashGap = 3.0,
  });

  @override
  BorderSide get top => BorderSide(color: color, width: width);
  @override
  BorderSide get bottom => BorderSide(color: color, width: width);

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(width);

  @override
  bool get isUniform => true;

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    TextDirection? textDirection,
    BoxShape shape = BoxShape.rectangle,
    BorderRadius? borderRadius,
  }) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke;

    final rrect = (borderRadius ?? BorderRadius.circular(20)).toRRect(rect.deflate(width / 2));
    final path = Path()..addRRect(rrect);

    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final nextDistance = distance + dashLength;
        final extractPath = metric.extractPath(distance, nextDistance.clamp(0.0, metric.length));
        canvas.drawPath(extractPath, paint);
        distance = nextDistance + dashGap;
      }
    }
  }

  @override
  ShapeBorder scale(double t) => DashedBorder(
        color: color,
        width: width * t,
        dashLength: dashLength * t,
        dashGap: dashGap * t,
      );
}
