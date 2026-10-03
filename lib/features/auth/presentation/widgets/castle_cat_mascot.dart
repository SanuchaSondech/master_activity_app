import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import 'painters/cat_mascot_painter.dart';

class PawTarget {
  final Offset left;
  final Offset right;
  final bool showBeans;

  const PawTarget({
    required this.left,
    required this.right,
    required this.showBeans,
  });
}

/// 🐱 Interactive Peekaboo Attic Cat Mascot Component
/// Handles breathing, blinking, peekaboo paw interpolation, and joyful heart tap reaction.
class CastleCatMascotWidget extends StatefulWidget {
  final Color? primaryColor;
  final Color? catFur;
  final Color? catInnerEar;
  final Color? catStripe;
  final Color? catBlush;
  final Color? catNose;
  final Color? catEye;
  final int catState;
  final int prevCatState;
  final Animation<double> breatheAnim;
  final Animation<double> blinkAnim;
  final Animation<double> pawTransitionAnim;
  final Animation<double> jumpAnim;
  final Animation<double>? tailAnim;
  final VoidCallback? onCatTapped;

  const CastleCatMascotWidget({
    super.key,
    this.primaryColor,
    this.catFur,
    this.catInnerEar,
    this.catStripe,
    this.catBlush,
    this.catNose,
    this.catEye,
    required this.catState,
    required this.prevCatState,
    required this.breatheAnim,
    required this.blinkAnim,
    required this.pawTransitionAnim,
    required this.jumpAnim,
    this.tailAnim,
    this.onCatTapped,
  });

  @override
  State<CastleCatMascotWidget> createState() => _CastleCatMascotWidgetState();
}

class _CastleCatMascotWidgetState extends State<CastleCatMascotWidget> {
  bool _showCatHeart = false;

  static PawTarget getPawTarget(int state) {
    switch (state) {
      case 1:
        // Hide eyes completely (both paws covering eyes)
        return const PawTarget(
          left: Offset(4, -14),
          right: Offset(-4, -14),
          showBeans: true,
        );
      case 2:
        // Peek: left paw down, right paw covering eye
        return const PawTarget(
          left: Offset(2, -5),
          right: Offset(-4, -14),
          showBeans: true,
        );
      case 3:
        // Looking down
        return const PawTarget(
          left: Offset(0, 0),
          right: Offset(0, 0),
          showBeans: false,
        );
      default:
        // Resting peacefully on the sill
        return const PawTarget(
          left: Offset(0, 0),
          right: Offset(0, 0),
          showBeans: false,
        );
    }
  }

  void _triggerHeart() {
    HapticFeedback.lightImpact();
    widget.onCatTapped?.call();
    setState(() => _showCatHeart = true);
    Future.delayed(const Duration(milliseconds: 850), () {
      if (mounted) setState(() => _showCatHeart = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([
          widget.breatheAnim,
          widget.blinkAnim,
          widget.pawTransitionAnim,
          widget.jumpAnim,
          if (widget.tailAnim != null) widget.tailAnim!,
        ]),
        builder: (context, _) {
          final breatheY = widget.breatheAnim.value;
          final jumpY = widget.jumpAnim.value;

          // Blinking calculation (soft blink in the last 4% of 4.2s cycle = 168ms)
          final blinkProgress = widget.blinkAnim.value;
          final bool isBlinking = blinkProgress > 0.96;

          // Interpolated Paw offsets between previous and current state
          final pawProgress = widget.pawTransitionAnim.value;
          final currentTarget = getPawTarget(widget.catState);
          final prevTarget = getPawTarget(widget.prevCatState);

          final leftPawOffset = Offset.lerp(prevTarget.left, currentTarget.left, pawProgress)!;
          final rightPawOffset = Offset.lerp(prevTarget.right, currentTarget.right, pawProgress)!;
          final showBeans = currentTarget.showBeans && pawProgress > 0.4;
          final headExtraY = (widget.catState == 3) ? 2.5 : 0.0;
          final tailAngle = widget.tailAnim?.value ?? 0.0;

          return GestureDetector(
            onTap: _triggerHeart,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 64,
                  height: 64,
                  child: CustomPaint(
                    size: const Size(64, 64),
                    painter: CatMascotPainter(
                      woodDark: context.palette.woodDark,
                      woodWarm: context.palette.woodWarm,
                      catFur: widget.catFur ?? context.palette.catFur,
                      catInnerEar: widget.catInnerEar ?? context.palette.catInnerEar,
                      catStripe: widget.catStripe ?? context.palette.catStripe,
                      catBlush: widget.catBlush ?? context.palette.catBlush,
                      catNose: widget.catNose ?? context.palette.catNose,
                      catEye: widget.catEye ?? context.palette.catEye,
                      windowFrameIvory: context.palette.windowFrameIvory,
                      windowGlowInner: context.palette.windowGlowInner,
                      windowGlowOuter: context.palette.windowGlowOuter,
                      catPawBeans: context.palette.catPawBeans,
                      breatheY: breatheY + headExtraY + jumpY,
                      isBlinking: isBlinking,
                      leftPawOffset: leftPawOffset,
                      rightPawOffset: rightPawOffset,
                      showPinkBeans: showBeans,
                      lookingDown: widget.catState == 3,
                      tailAngle: tailAngle,
                    ),
                  ),
                ),
                if (_showCatHeart)
                  Positioned(
                    top: -14,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 700),
                      builder: (context, val, child) {
                        return Opacity(
                          opacity: (1.0 - val).clamp(0.0, 1.0),
                          child: Transform.translate(
                            offset: Offset(0, -12 * val),
                            child: FaIcon(
                              FontAwesomeIcons.solidHeart,
                              color: widget.primaryColor ?? context.palette.primary,
                              size: 14,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
