import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import 'package:master_activity_app/core/utils/app_assets.dart';
import '../shared/coming_soon_dialog.dart';

/// 🎨 ส่วนเลือกธีมและพาเลทสีแบบ 2-Axis Matrix
/// แถบที่ 1: แคปซูลสกินตัวละคร (Cat, Hamster, Dog, Rabbit)
/// แถบที่ 2: การ์ดพาเลทสี 6 ช่องไดนามิก (Zero Hardcoding Rule)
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
    final colors = context.colors;
    final skinsAsync = ref.watch(allThemeSkinsProvider);
    final palettesAsync = ref.watch(allColorPalettesProvider);
    final selectedSkinKey = ref.watch(selectedSkinKeyProvider);
    final selectedPaletteKey = ref.watch(selectedPaletteKeyProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.woodDark, width: 2),
        boxShadow: [
          BoxShadow(
            color: colors.woodDark.withValues(alpha: 0.15),
            offset: const Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🏷️ หัวเรื่องหมวดหมู่
          Row(
            children: [
              Icon(
                Icons.palette_rounded,
                color: colors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'ธีมและพาเลทสีประจำตัว',
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.prompt(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: colors.woodDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 🐾 แถบสกินตัวละคร (Character Theme Capsules)
          Text(
            'ตัวละครมาสคอต',
            style: GoogleFonts.prompt(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: colors.woodDark.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 8),

          skinsAsync.when(
            data: (skins) {
              return SizedBox(
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: skins.length,
                  separatorBuilder: (ctx, i) => const SizedBox(width: 10),
                  itemBuilder: (ctx, i) {
                    final skin = skins[i];
                    final isSelected = skin.key == selectedSkinKey;
                    final isLocked = !skin.isUnlocked;

                    return GestureDetector(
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? colors.primary : colors.wallPaper,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: colors.woodDark,
                            width: isSelected ? 2.2 : 1.5,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: colors.woodDark.withValues(alpha: 0.3),
                                    offset: const Offset(0, 2),
                                    blurRadius: 0,
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              skin.mascot.icon,
                              width: 24,
                              height: 24,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              skin.name,
                              style: GoogleFonts.prompt(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : colors.woodDark,
                              ),
                            ),
                            if (isLocked) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFC85A3F),
                                  shape: BoxShape.circle,
                                ),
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
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
            loading: () => const SizedBox(height: 52),
            error: (err, _) => const SizedBox.shrink(),
          ),

          const SizedBox(height: 14),

          // 🎨 แถบพาเลทสี 6 ช่องไดนามิก (Zero Hardcoding Rule)
          Text(
            'ชุดโทนสี (Dynamic 6-Slot Swatches)',
            style: GoogleFonts.prompt(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: colors.woodDark.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 8),

          palettesAsync.when(
            data: (palettes) {
              return SizedBox(
                height: 84,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: palettes.length,
                  separatorBuilder: (ctx, i) => const SizedBox(width: 10),
                  itemBuilder: (ctx, i) {
                    final palette = palettes[i];
                    final isSelected = palette.key == selectedPaletteKey;
                    final isLocked = !palette.isUnlocked;

                    // สกัด 6 สีเด่นจาก Light Tokens ตามสเปก
                    final tokens = palette.light;
                    final sixColors = [
                      tokens.background,
                      tokens.surface,
                      tokens.primary,
                      tokens.secondary,
                      tokens.accent,
                      tokens.woodDark,
                    ];

                    return GestureDetector(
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
                        width: 130,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colors.wallPaper,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? colors.primary
                                : colors.woodDark.withValues(alpha: 0.5),
                            width: isSelected ? 2.5 : 1.5,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color:
                                        colors.primary.withValues(alpha: 0.25),
                                    offset: const Offset(0, 3),
                                    blurRadius: 4,
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // แถวชื่อและสถานะ
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    palette.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.prompt(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: colors.woodDark,
                                    ),
                                  ),
                                ),
                                if (isSelected)
                                  Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: colors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.check,
                                      size: 10,
                                      color: Colors.white,
                                    ),
                                  )
                                else if (isLocked)
                                  Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFC85A3F),
                                      shape: BoxShape.circle,
                                    ),
                                    child: SvgPicture.asset(
                                      IconAssets.lockPadlockConst,
                                      width: 8,
                                      height: 8,
                                      colorFilter: const ColorFilter.mode(
                                        Colors.white,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const Spacer(),

                            // แคปซูล 6 ช่องสีไดนามิก
                            Container(
                              height: 18,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(
                                  color: colors.woodDark.withValues(alpha: 0.6),
                                  width: 1.2,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Row(
                                  children: sixColors.map((color) {
                                    return Expanded(
                                      child: Container(color: color),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
            loading: () => const SizedBox(height: 84),
            error: (err, _) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
