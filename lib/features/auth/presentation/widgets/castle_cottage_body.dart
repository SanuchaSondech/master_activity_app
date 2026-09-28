import 'package:flutter/material.dart';
import 'package:master_activity_app/core/theme/app_colors.dart';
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

  Widget _buildTimberBeam({required bool isLeft}) {
    return Container(
      width: 10,
      decoration: BoxDecoration(
        border: Border(
          right: isLeft ? const BorderSide(color: AppColors.woodDark, width: 2) : BorderSide.none,
          left: !isLeft ? const BorderSide(color: AppColors.woodDark, width: 2) : BorderSide.none,
        ),
      ),
      child: const CustomPaint(
        painter: TimberPlankPainter(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 316,
      decoration: const BoxDecoration(
        color: AppColors.wallPaper,
        border: Border(
          left: BorderSide(color: AppColors.woodDark, width: 3.5),
          right: BorderSide(color: AppColors.woodDark, width: 3.5),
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
            child: _buildTimberBeam(isLeft: true),
          ),

          // 🌲 Right Timber Post Beam (Checkered Plank Texture)
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            child: _buildTimberBeam(isLeft: false),
          ),

          // 🌿 Botanical Ivy Vines Climbing Left Timber Post
          const Positioned(
            top: 8,
            left: 1,
            child: CustomPaint(
              size: Size(14, 90),
              painter: IvyVinesPainter(),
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
                    child: const CustomPaint(
                      size: Size(20, 38),
                      painter: HangingLanternPainter(
                        woodDark: AppColors.woodDark,
                        woodFrame: AppColors.woodFrame,
                        glassColor: AppColors.butterToast,
                        glowColor: AppColors.brassGold,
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
