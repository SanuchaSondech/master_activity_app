import 'package:flutter/material.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import 'painters/castle_roof_painter.dart';

/// 🏡 Lego Component: Castle Gable Roof Section
/// Combines the pointed gable roof with clipped scalloped shingles, brick chimney,
/// animated vector smoke puffs, and the circular dormer attic window holding the cat mascot.
class CastleRoofSection extends StatelessWidget {
  final Color? roofColor;
  final Color? shingleColor;
  final Animation<double> smokePuffAnim;
  final Widget catMascot;

  const CastleRoofSection({
    super.key,
    this.roofColor,
    this.shingleColor,
    required this.smokePuffAnim,
    required this.catMascot,
  });

  static const double roofWidth = 326.0;
  static const double roofHeight = 148.0;

  Widget _buildSmokePuffs(Color woodDarkColor) {
    final puffDecoration1 = BoxDecoration(
      color: Colors.white.withValues(alpha: 0.88),
      shape: BoxShape.circle,
      border: Border.all(color: woodDarkColor, width: 1.4),
    );

    final puffDecoration2 = BoxDecoration(
      color: Colors.white.withValues(alpha: 0.8),
      shape: BoxShape.circle,
      border: Border.all(color: woodDarkColor, width: 1.4),
    );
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
                    decoration: puffDecoration1,
                  ),
                ),
                Transform.translate(
                  offset: Offset(5, dy * 0.7 - 8),
                  child: Container(
                    width: 17,
                    height: 17,
                    decoration: puffDecoration2,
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
    final palette = context.palette;

    return RepaintBoundary(
      child: SizedBox(
        width: roofWidth,
        height: roofHeight,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            // 💨 Animated Smoke Puffs (Centered over Chimney Flue at x=251)
            Positioned(
              right: 60,
              top: -6,
              child: _buildSmokePuffs(palette.woodDark),
            ),

            // Masterpiece SVG Painted Roof & Chimney
            CustomPaint(
              size: const Size(roofWidth, roofHeight),
              painter: CastleRoofPainter(
                roofColor: roofColor ?? palette.castleRoof,
                shingleColor: shingleColor ?? palette.castleRoofDark,
                woodDark: palette.woodDark,
                woodWarm: palette.woodWarm,
                woodFrame: palette.woodFrame,
                brassGold: palette.brassGold,
                butterToast: palette.butterToast,
                chimneyCap: palette.chimneyCap,
                chimneyBrick: palette.chimneyBrick,
              ),
            ),

            // 🐱 Beautiful Chibi Cat in Circular Attic Window
            Positioned(
              top: 40.0,
              child: catMascot,
            ),
          ],
        ),
      ),
    );
  }
}
