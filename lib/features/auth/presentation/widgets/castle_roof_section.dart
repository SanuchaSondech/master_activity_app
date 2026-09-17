import 'package:flutter/material.dart';
import 'package:master_activity_app/core/theme/app_colors.dart';
import 'package:master_activity_app/core/theme/castle_theme.dart';
import 'painters/castle_roof_painter.dart';

/// 🏡 Lego Component: Castle Gable Roof Section
/// Combines the pointed gable roof with clipped scalloped shingles, brick chimney,
/// animated vector smoke puffs, and the circular dormer attic window holding the cat mascot.
class CastleRoofSection extends StatelessWidget {
  final CastleAtmosphereTheme atmosphere;
  final bool isKeyboardOpen;
  final Animation<double> smokePuffAnim;
  final Widget catMascot;

  const CastleRoofSection({
    super.key,
    required this.atmosphere,
    required this.isKeyboardOpen,
    required this.smokePuffAnim,
    required this.catMascot,
  });

  static const double roofWidth = 326.0;
  static const double roofHeight = 148.0;

  Widget _buildSmokePuffs() {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: smokePuffAnim,
        builder: (context, _) {
          final dy = smokePuffAnim.value;
          return SizedBox(
            width: 32,
            height: 40,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Transform.translate(
                  offset: Offset(-3, dy),
                  child: Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.88),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.woodDark, width: 1.4),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(5, dy * 0.7 - 8),
                  child: Container(
                    width: 17,
                    height: 17,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.8),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.woodDark, width: 1.4),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: roofWidth,
        height: isKeyboardOpen ? 116.0 : roofHeight,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            // 💨 Animated Smoke Puffs (Centered over Chimney Flue at x=251)
            Positioned(
              right: 60,
              top: isKeyboardOpen ? -14 : -6,
              child: _buildSmokePuffs(),
            ),

            // Masterpiece SVG Painted Roof & Chimney
            CustomPaint(
              size: Size(roofWidth, isKeyboardOpen ? 116.0 : roofHeight),
              painter: CastleRoofPainter(
                roofColor: atmosphere.primary,
                shingleColor: atmosphere.dark,
                woodDark: AppColors.woodDark,
                woodWarm: AppColors.woodWarm,
                woodFrame: AppColors.woodFrame,
                brassGold: AppColors.brassGold,
                butterToast: AppColors.butterToast,
              ),
            ),

            // 🐱 Beautiful Chibi Cat in Circular Attic Window
            Positioned(
              top: isKeyboardOpen ? 18.0 : 40.0,
              child: catMascot,
            ),
          ],
        ),
      ),
    );
  }
}
