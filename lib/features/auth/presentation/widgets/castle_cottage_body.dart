import 'package:flutter/material.dart';
import '../../../../core/theme/extensions/theme_context_x.dart';
import 'painters/cottage_decor_painters.dart';

/// 🏰 Lego Component: Castle Cottage Body
/// Renders the main cottage structure with timber posts, climbing botanical ivy,
/// swaying brass lantern, and encloses the authentication form and castle door.
class CastleCottageBody extends StatelessWidget {
  final Animation<double> lanternSwayAnim;
  final Widget form;
  final Widget? door;

  const CastleCottageBody({
    super.key,
    required this.lanternSwayAnim,
    required this.form,
    this.door,
  });

  Widget _buildTimberBeam({
    required bool isLeft,
    required Color woodDark,
    required Color timberLight,
    required Color timberDark,
  }) {
    return Container(
      width: 10,
      decoration: BoxDecoration(
        border: Border(
          right: isLeft ? BorderSide(color: woodDark, width: 2) : BorderSide.none,
          left: !isLeft ? BorderSide(color: woodDark, width: 2) : BorderSide.none,
        ),
      ),
      child: CustomPaint(
        painter: TimberPlankPainter(
          timberLight: timberLight,
          timberDark: timberDark,
          woodDark: woodDark,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      width: 316,
      decoration: BoxDecoration(
        color: palette.wallPaper,
        border: Border(
          left: BorderSide(color: palette.woodDark, width: 3.5),
          right: BorderSide(color: palette.woodDark, width: 3.5),
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 🌲 Left Timber Post Beam (Checkered Plank Texture)
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            child: _buildTimberBeam(
              isLeft: true,
              woodDark: palette.woodDark,
              timberLight: palette.timberLight,
              timberDark: palette.timberDark,
            ),
          ),

          // 🌲 Right Timber Post Beam (Checkered Plank Texture)
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            child: _buildTimberBeam(
              isLeft: false,
              woodDark: palette.woodDark,
              timberLight: palette.timberLight,
              timberDark: palette.timberDark,
            ),
          ),

          // 🌿 Botanical Ivy Vines Climbing Left Timber Post
          Positioned(
            top: 8,
            left: 1,
            child: CustomPaint(
              size: const Size(14, 90),
              painter: IvyVinesPainter(
                ivyStem: palette.ivyStem,
                ivyLeaf: palette.ivyLeaf,
                woodDark: palette.woodDark,
              ),
            ),
          ),

          // 🏮 Swaying Brass Lantern Hanging from Right Timber Post
          Positioned(
            top: 24,
            right: 11,
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: lanternSwayAnim,
                builder: (context, _) {
                  return Transform.rotate(
                    angle: lanternSwayAnim.value,
                    alignment: Alignment.topCenter,
                    child: CustomPaint(
                      size: const Size(20, 38),
                      painter: HangingLanternPainter(
                        woodDark: palette.woodDark,
                        woodFrame: palette.woodFrame,
                        glassColor: palette.butterToast,
                        glowColor: palette.brassGold,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Core Form & Castle Door Content (Padded between Timber Posts)
          Padding(
            padding: const EdgeInsets.only(left: 18, right: 18, top: 14, bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                form,
                if (door != null) ...[
                  const SizedBox(height: 12),
                  door!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
