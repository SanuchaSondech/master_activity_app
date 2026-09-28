import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../models/holiday_model.dart';
import '../../utils/app_assets.dart';

/// 🛑 ป้ายแจ้งเตือนวันหยุดนักขัตฤกษ์ (Holiday Banner)
class CalendarHolidayBanner extends StatelessWidget {
  final Holiday holiday;

  const CalendarHolidayBanner({
    super.key,
    required this.holiday,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F5F0),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5DDD3), width: 1),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            AppAssets.marker.holidayStop,
            width: 18,
            height: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  holiday.localName,
                  style: const TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5E5955),
                  ),
                ),
                Text(
                  'วันหยุดนักขัตฤกษ์ (${holiday.countryCode})',
                  style: const TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 10,
                    color: Color(0xFF8A817C),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
