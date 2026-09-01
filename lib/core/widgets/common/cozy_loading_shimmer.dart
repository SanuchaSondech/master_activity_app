import 'package:flutter/material.dart';

/// ⏳ Loading Skeleton สไตล์ Cozy Cats & Soup (Shimmer Animation)
class CozyLoadingSkeleton extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const CozyLoadingSkeleton({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius = 12.0,
  });

  @override
  State<CozyLoadingSkeleton> createState() => _CozyLoadingSkeletonState();
}

class _CozyLoadingSkeletonState extends State<CozyLoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.35, end: 0.75).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: const Color(0xFFE5DDD3).withValues(alpha: _animation.value),
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        );
      },
    );
  }
}

/// 🗂️ รายการ Loading Skeleton จำลอง Event Card หลายแถว
class CozyEventListSkeleton extends StatelessWidget {
  final int count;

  const CozyEventListSkeleton({
    super.key,
    this.count = 2,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(count, (index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF6EE),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5DDD3)),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CozyLoadingSkeleton(width: 24, height: 24, borderRadius: 6),
                  SizedBox(width: 8),
                  Expanded(child: CozyLoadingSkeleton(height: 16, borderRadius: 6)),
                  SizedBox(width: 16),
                  CozyLoadingSkeleton(width: 50, height: 16, borderRadius: 6),
                ],
              ),
              SizedBox(height: 8),
              CozyLoadingSkeleton(width: 140, height: 12, borderRadius: 4),
            ],
          ),
        );
      }),
    );
  }
}
