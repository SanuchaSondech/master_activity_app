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

    final defaultHeight = (availableHeight * 0.72).clamp(360.0, 560.0);
    final calculatedHeight = (targetHeight ?? defaultHeight).clamp(170.0, availableHeight - 32.0);
    final calculatedWidth = (screenSize.width * 0.90).clamp(320.0, 420.0);

    // Calculate safe top offset with keyboard awareness
    final double rawTop = (availableHeight - calculatedHeight) / 2;
    final double top = rawTop < 16.0 ? 16.0 : rawTop;
    final targetRect = Rect.fromLTWH(
      (screenSize.width - calculatedWidth) / 2,
      top,
      calculatedWidth,
      calculatedHeight,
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
