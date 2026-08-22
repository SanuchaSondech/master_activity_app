import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/utils/app_assets.dart';
import '../../../../core/widgets/mini_calendar_item.dart';

class CalendarShelf extends StatefulWidget {
  const CalendarShelf({super.key});
  @override
  State<CalendarShelf> createState() => _CalendarShelfState();
}

class _CalendarShelfState extends State<CalendarShelf> {
  // พื้นที่ตัวแปร State
  int index = 0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110, // ความสูงพื้นที่หิ้งไม้ให้กระชับพอดี
      width: double.infinity,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // 📅 1. [เลเยอร์หลัง] ปฏิทินจิ๋ว (ขาเสียบลงหลังคานไม้)
          Positioned(
            bottom: 25, // ปรับระดับให้ขาตั้งเสียบพอดีกับคานไม้
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                MiniCalendarItem(
                  calendarSvg: AppAssets.basic1Svg,
                  standSvg: AppAssets.wooden1Svg,
                  title: 'งาน 💼',
                  isSelected: index == 0,
                  onTap: () => setState(() => index = 0),
                ),
                const SizedBox(width: 16),
                MiniCalendarItem(
                  calendarSvg: AppAssets.basic2Svg,
                  standSvg: AppAssets.wooden1Svg,
                  title: 'ส่วนตัว 🏠',
                  isSelected: index == 1,
                  onTap: () => setState(() => index = 1),
                ),
                const SizedBox(width: 16),
                MiniCalendarItem(
                  calendarSvg: AppAssets.basic1Svg,
                  standSvg: AppAssets.wooden1Svg,
                  title: 'เที่ยว ✈️',
                  isSelected: index == 2,
                  onTap: () => setState(() => index = 2),
                ),
              ],
            ),
          ),

          // 🪵 2. [เลเยอร์หน้า] รูปหิ้งไม้ SVG
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SvgPicture.asset(
              AppAssets.shelfSvg,
              height: 50,
              fit: BoxFit.fill,
            ),
          ),
        ],
      ),
    );
  }
}
