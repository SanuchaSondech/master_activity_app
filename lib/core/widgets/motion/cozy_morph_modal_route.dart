import 'package:flutter/material.dart';

/// Origin-aware modal morphing route with dynamic height and spring bloom
class CozyMorphModalRoute<T> extends PageRoute<T> {
  final Rect sourceRect;
  final WidgetBuilder builder;
  final double? targetHeight;

  CozyMorphModalRoute({
    required this.sourceRect,
    required this.builder,
    this.targetHeight,
  });

  @override
  bool get opaque => false;

  @override
  bool get maintainState => true;

  @override
  bool get barrierDismissible => true;

  @override
  Color? get barrierColor => Colors.black.withValues(alpha: 0.45);

  @override
  String? get barrierLabel => 'Dismiss';

  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 260);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return builder(context);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final mediaQuery = MediaQuery.of(context);
    final screenSize = mediaQuery.size;
    final viewInsets = mediaQuery.viewInsets;
    final availableHeight = screenSize.height - viewInsets.bottom;

    final defaultHeight = (availableHeight * 0.65).clamp(320.0, 520.0);
    final calculatedHeight = (targetHeight ?? defaultHeight).clamp(240.0, availableHeight - 40.0);
    final calculatedWidth = (screenSize.width * 0.90).clamp(300.0, 420.0);

    // Calculate center offset with keyboard awareness
    final centerY = (availableHeight / 2).clamp(calculatedHeight / 2 + 20.0, screenSize.height - calculatedHeight / 2 - 20.0);
    final targetRect = Rect.fromCenter(
      center: Offset(screenSize.width / 2, centerY),
      width: calculatedWidth,
      height: calculatedHeight,
    );

    final curve = animation.status == AnimationStatus.reverse
        ? Curves.easeInCubic
        : Curves.easeOutBack;

    final rectAnimation = RectTween(begin: sourceRect, end: targetRect).animate(
      CurvedAnimation(parent: animation, curve: curve),
    );

    final radiusAnimation = Tween<double>(begin: 12.0, end: 22.0).animate(
      CurvedAnimation(parent: animation, curve: Curves.easeOut),
    );

    final fadeAnimation = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(parent: animation, curve: const Interval(0.0, 0.4, curve: Curves.easeOut)),
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final currentRect = rectAnimation.value ?? targetRect;
        return Stack(
          children: [
            Positioned.fromRect(
              rect: currentRect,
              child: FadeTransition(
                opacity: fadeAnimation,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(radiusAnimation.value),
                  child: Material(
                    color: Colors.transparent,
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
