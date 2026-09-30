import 'package:flutter/material.dart';
import '../../../../core/theme/extensions/theme_context_x.dart';

/// 🪨 Lego Component: Castle Foundation Cobblestones
/// Forms the sturdy masonry cobblestone base directly beneath the wooden cottage body.
class CastleFoundationStones extends StatelessWidget {
  const CastleFoundationStones({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      width: 316,
      height: 14,
      decoration: BoxDecoration(
        color: palette.stoneBase,
        border: Border(
          left: BorderSide(color: palette.woodDark, width: 3.5),
          right: BorderSide(color: palette.woodDark, width: 3.5),
          bottom: BorderSide(color: palette.woodDark, width: 3.5),
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(14),
          bottomRight: Radius.circular(14),
        ),
        boxShadow: [
          BoxShadow(
            color: palette.woodDark,
            offset: const Offset(0, 3),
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
              color: palette.stoneDark,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}
