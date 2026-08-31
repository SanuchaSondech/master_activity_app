import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../models/calendar_style.dart';

/// 📅 แถบสไลด์แนวนอนเลือกดูดีไซน์ปฏิทินแบบ SVG ล้วน (Horizontal Style Carousel)
class EditCalendarStyleCarousel extends StatelessWidget {
  final CalendarStyle selectedStyle;
  final ValueChanged<CalendarStyle> onStyleSelected;

  const EditCalendarStyleCarousel({
    super.key,
    required this.selectedStyle,
    required this.onStyleSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'เลือกรูปแบบปฏิทิน',
          style: TextStyle(
            fontFamily: 'Prompt',
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF3D405B),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 74,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: CalendarStyle.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final style = CalendarStyle.values[index];
              final isSelected = (selectedStyle == style);

              return GestureDetector(
                onTap: () => onStyleSelected(style),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 72,
                  height: 72,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFFFF8F5) : const Color(0xFFFAF6EE),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? const Color(0xFFE07A5F) : const Color(0xFFE5DDD3),
                      width: isSelected ? 2.0 : 1.0,
                    ),
                    boxShadow: isSelected
                        ? const [
                            BoxShadow(
                              color: Color(0x18E07A5F),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            )
                          ]
                        : null,
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      style.svgAsset,
                      width: 44,
                      height: 48,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
