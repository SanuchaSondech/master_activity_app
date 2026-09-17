import 'package:flutter/material.dart';
import 'package:master_activity_app/core/theme/app_colors.dart';

/// 🪨 Lego Component: Castle Foundation Cobblestones
/// Forms the sturdy masonry cobblestone base directly beneath the wooden cottage body.
class CastleFoundationStones extends StatelessWidget {
  const CastleFoundationStones({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 316,
      height: 14,
      decoration: BoxDecoration(
        color: AppColors.stoneBase,
        border: const Border(
          left: BorderSide(color: AppColors.woodDark, width: 3.5),
          right: BorderSide(color: AppColors.woodDark, width: 3.5),
          bottom: BorderSide(color: AppColors.woodDark, width: 3.5),
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(14),
          bottomRight: Radius.circular(14),
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.woodDark,
            offset: Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(
          4,
          (_) => Container(
            width: 44,
            height: 6,
            decoration: BoxDecoration(
              color: AppColors.stoneDark,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}
