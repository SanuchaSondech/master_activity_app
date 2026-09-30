import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

import '../extensions/theme_context_x.dart';
import '../models/color_palette_model.dart';
import '../models/theme_skin_model.dart';
import '../models/unlock_type.dart';
import '../providers/theme_providers.dart';

/// 🎨 Cozy Theme & Color Palette Selector (Phase 3 Component)
/// รองรับการเลือก Visual Skin (Mascot & Texture) และ Color Palette (Light/Dark Tokens)
/// อย่างเป็นอิสระต่อกันตามหลัก 2-Axis Theme Matrix
class ThemePaletteSelector extends ConsumerWidget {
  final bool showHeader;
  final VoidCallback? onMorePalettesPressed;

  const ThemePaletteSelector({
    super.key,
    this.showHeader = true,
    this.onMorePalettesPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final activeSkin = ref.watch(activeThemeSkinProvider);
    final activePalette = ref.watch(activeColorPaletteProvider);
    final allSkinsAsync = ref.watch(allThemeSkinsProvider);
    final allPalettesAsync = ref.watch(allColorPalettesProvider);
    final currentThemeMode = ref.watch(themeModeProvider);

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.woodDark.withValues(alpha: 0.15), width: 1.5),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showHeader) ...[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      '🎨 ธีมและสีสัน',
                      style: GoogleFonts.prompt(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: palette.woodDark,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: palette.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Cozy Matrix',
                        style: GoogleFonts.prompt(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: palette.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                // Light / Dark / System Mode Capsule Switch
                _ThemeModeSwitch(
                  currentMode: currentThemeMode,
                  onModeChanged: (mode) {
                    HapticFeedback.selectionClick();
                    ref.read(themeModeProvider.notifier).setThemeMode(mode);
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],

          // 1️⃣ Section 1: Visual Theme Skins (Mascots & Surface Style)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 2,
            children: [
              Text(
                'สัตว์เลี้ยงประจำธีม (Mascot)',
                style: GoogleFonts.prompt(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: palette.woodDark.withValues(alpha: 0.8),
                ),
              ),
              Text(
                '• ${activeSkin.name}',
                style: GoogleFonts.prompt(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: palette.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          allSkinsAsync.when(
            data: (skins) => _SkinCapsuleRow(
              skins: skins,
              activeKey: activeSkin.key,
              onSelectSkin: (skin) => _handleSkinSelected(context, ref, skin),
            ),
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
            error: (err, stack) => Text(
              'ไม่สามารถโหลดสกินได้',
              style: GoogleFonts.prompt(fontSize: 12, color: palette.error),
            ),
          ),

          const SizedBox(height: 16),

          // 2️⃣ Section 2: Color Palettes
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 2,
            children: [
              Text(
                'พาเลทสี (Color Palette)',
                style: GoogleFonts.prompt(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: palette.woodDark.withValues(alpha: 0.8),
                ),
              ),
              Text(
                '• ${activePalette.name}',
                style: GoogleFonts.prompt(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: palette.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          allPalettesAsync.when(
            data: (palettes) => _PaletteSwatchRow(
              palettes: palettes,
              activeKey: activePalette.key,
              onSelectPalette: (p) => _handlePaletteSelected(context, ref, p),
              onMorePressed: onMorePalettesPressed ??
                  () => _showComingSoonToast(context, 'คลังพาเลทสีเพิ่มเติมจะเปิดให้บริการเร็วๆ นี้ 🎨'),
            ),
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
            error: (err, stack) => Text(
              'ไม่สามารถโหลดพาเลทสีได้',
              style: GoogleFonts.prompt(fontSize: 12, color: palette.error),
            ),
          ),
        ],
      ),
    );
  }

  void _handleSkinSelected(BuildContext context, WidgetRef ref, ThemeSkinModel skin) {
    HapticFeedback.lightImpact();
    if (!skin.isUnlocked) {
      final reason = skin.unlockType == UnlockType.achievement
          ? '🏆 ปลดล็อกเมื่อทำภารกิจ "ผู้ดูแลปราสาท" สำเร็จ'
          : '🔒 สกินนี้สำหรับสมาชิก VIP หรือระดับพรีเมียม';
      _showComingSoonToast(context, reason);
      return;
    }

    ref.read(selectedSkinKeyProvider.notifier).setSkinKey(skin.key);
  }

  void _handlePaletteSelected(BuildContext context, WidgetRef ref, ColorPaletteModel palette) {
    HapticFeedback.lightImpact();
    if (!palette.isUnlocked) {
      final reason = palette.unlockType == UnlockType.achievement
          ? '🏆 ปลดล็อกเมื่อสะสมการบันทึกกิจกรรมครบ 30 วัน'
          : '🔒 พาเลทสีนี้สำหรับสมาชิก VIP';
      _showComingSoonToast(context, reason);
      return;
    }

    ref.read(selectedPaletteKeyProvider.notifier).setPaletteKey(palette.key);
  }

  void _showComingSoonToast(BuildContext context, String message) {
    final palette = context.palette;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.prompt(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: palette.woodDark,
          ),
        ),
        backgroundColor: palette.butterToast,
        behavior: SnackBarBehavior.floating,
        elevation: 4,
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: palette.woodDark, width: 1.5),
        ),
        duration: const Duration(milliseconds: 2200),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 🔘 Sub-Widget: Theme Mode Switch (Light / Dark / System)
// ---------------------------------------------------------------------------
class _ThemeModeSwitch extends StatelessWidget {
  final ThemeMode currentMode;
  final ValueChanged<ThemeMode> onModeChanged;

  const _ThemeModeSwitch({
    required this.currentMode,
    required this.onModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.woodDark.withValues(alpha: 0.15)),
      ),
      padding: const EdgeInsets.all(2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ModeIconBtn(
            icon: Icons.wb_sunny_rounded,
            isSelected: currentMode == ThemeMode.light,
            tooltip: 'โหมดสว่าง',
            onTap: () => onModeChanged(ThemeMode.light),
          ),
          _ModeIconBtn(
            icon: Icons.nights_stay_rounded,
            isSelected: currentMode == ThemeMode.dark,
            tooltip: 'โหมดมืด',
            onTap: () => onModeChanged(ThemeMode.dark),
          ),
          _ModeIconBtn(
            icon: Icons.brightness_auto_rounded,
            isSelected: currentMode == ThemeMode.system,
            tooltip: 'ตามระบบ',
            onTap: () => onModeChanged(ThemeMode.system),
          ),
        ],
      ),
    );
  }
}

class _ModeIconBtn extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final String tooltip;
  final VoidCallback onTap;

  const _ModeIconBtn({
    required this.icon,
    required this.isSelected,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
          decoration: BoxDecoration(
            color: isSelected ? palette.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            icon,
            size: 14,
            color: isSelected ? Colors.white : palette.textSecondary,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 🐱 Sub-Widget: Capsule Buttons Row for Theme Skins
// ---------------------------------------------------------------------------
class _SkinCapsuleRow extends StatelessWidget {
  final List<ThemeSkinModel> skins;
  final String activeKey;
  final ValueChanged<ThemeSkinModel> onSelectSkin;

  const _SkinCapsuleRow({
    required this.skins,
    required this.activeKey,
    required this.onSelectSkin,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: skins.map((skin) {
          final isSelected = skin.key == activeKey;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _SkinCapsuleButton(
              skin: skin,
              isSelected: isSelected,
              onTap: () => onSelectSkin(skin),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SkinCapsuleButton extends StatefulWidget {
  final ThemeSkinModel skin;
  final bool isSelected;
  final VoidCallback onTap;

  const _SkinCapsuleButton({
    required this.skin,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_SkinCapsuleButton> createState() => _SkinCapsuleButtonState();
}

class _SkinCapsuleButtonState extends State<_SkinCapsuleButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final skin = widget.skin;
    final isSelected = widget.isSelected;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected
                ? palette.primary.withValues(alpha: 0.16)
                : palette.background,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected
                  ? palette.primary
                  : palette.woodDark.withValues(alpha: 0.18),
              width: isSelected ? 2.0 : 1.2,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: palette.primary.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Mascot Icon / SVG
              _buildMascotIcon(skin, palette, isSelected),
              const SizedBox(width: 7),
              // Skin Name
              Text(
                skin.name,
                style: GoogleFonts.prompt(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? palette.primaryDark : palette.woodDark,
                ),
              ),
              // Badge (Lock / Trophy)
              if (!skin.isUnlocked) ...[
                const SizedBox(width: 5),
                _buildLockBadge(skin, palette),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMascotIcon(ThemeSkinModel skin, dynamic palette, bool isSelected) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isSelected
            ? palette.primary.withValues(alpha: 0.25)
            : palette.surfaceVariant.withValues(alpha: 0.5),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: SvgPicture.asset(
        skin.icon,
        width: 16,
        height: 16,
        placeholderBuilder: (_) => Icon(
          Icons.pets_rounded,
          size: 14,
          color: isSelected ? palette.primary : palette.woodDark,
        ),
      ),
    );
  }

  Widget _buildLockBadge(ThemeSkinModel skin, dynamic palette) {
    final isAchievement = skin.unlockType == UnlockType.achievement;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
      decoration: BoxDecoration(
        color: isAchievement
            ? palette.brassGold.withValues(alpha: 0.2)
            : palette.warning.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAchievement ? Icons.emoji_events_rounded : Icons.lock_rounded,
            size: 11,
            color: isAchievement ? palette.brassGold : palette.accent,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 🎨 Sub-Widget: Rounded Rectangle Palette Swatches Row
// ---------------------------------------------------------------------------
class _PaletteSwatchRow extends StatelessWidget {
  final List<ColorPaletteModel> palettes;
  final String activeKey;
  final ValueChanged<ColorPaletteModel> onSelectPalette;
  final VoidCallback onMorePressed;

  const _PaletteSwatchRow({
    required this.palettes,
    required this.activeKey,
    required this.onSelectPalette,
    required this.onMorePressed,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          ...palettes.map((p) {
            final isSelected = p.key == activeKey;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _PaletteSwatchCard(
                paletteModel: p,
                isSelected: isSelected,
                onTap: () => onSelectPalette(p),
              ),
            );
          }),
          // More button `...`
          _MorePalettesButton(onTap: onMorePressed),
        ],
      ),
    );
  }
}

class _PaletteSwatchCard extends StatefulWidget {
  final ColorPaletteModel paletteModel;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaletteSwatchCard({
    required this.paletteModel,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_PaletteSwatchCard> createState() => _PaletteSwatchCardState();
}

class _PaletteSwatchCardState extends State<_PaletteSwatchCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final currentPalette = context.palette;
    final item = widget.paletteModel;
    final isSelected = widget.isSelected;
    final colors = item.previewColors.isNotEmpty
        ? item.previewColors
        : [item.light.background, item.light.primary, item.light.secondary];

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 58,
          height: 64,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: currentPalette.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? currentPalette.primary
                  : currentPalette.woodDark.withValues(alpha: 0.16),
              width: isSelected ? 2.5 : 1.2,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: currentPalette.primary.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Stack(
            children: [
              // Color Stripes
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Row(
                  children: colors.map((c) {
                    return Expanded(
                      child: Container(color: c),
                    );
                  }).toList(),
                ),
              ),

              // Selection Checkmark Overlay
              if (isSelected)
                Center(
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: currentPalette.woodDark.withValues(alpha: 0.75),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),

              // Locked Badge Overlay
              if (!item.isUnlocked)
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: currentPalette.accent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 3,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.lock_rounded,
                      size: 10,
                      color: Colors.white,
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

// ---------------------------------------------------------------------------
// 🔘 Sub-Widget: More Palettes `...` Button
// ---------------------------------------------------------------------------
class _MorePalettesButton extends StatelessWidget {
  final VoidCallback onTap;

  const _MorePalettesButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Tooltip(
      message: 'ดูพาเลทสีทั้งหมด',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          width: 44,
          height: 64,
          margin: const EdgeInsets.only(left: 4),
          decoration: BoxDecoration(
            color: palette.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: palette.woodDark.withValues(alpha: 0.16),
              width: 1.2,
            ),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.more_horiz_rounded,
            size: 22,
            color: palette.woodDark.withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 📋 Helper: Bottom Sheet Presentation
// ---------------------------------------------------------------------------
abstract class ThemePaletteSelectorSheet {
  static Future<void> show(BuildContext context) {
    HapticFeedback.mediumImpact();
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        final palette = ctx.palette;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: palette.woodDark, width: 2),
              boxShadow: [
                BoxShadow(
                  color: palette.woodDark.withValues(alpha: 0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top drag handle
                Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(top: 10, bottom: 6),
                  decoration: BoxDecoration(
                    color: palette.woodDark.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const ThemePaletteSelector(showHeader: true),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}
