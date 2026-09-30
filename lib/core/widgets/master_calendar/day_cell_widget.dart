import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../models/calendar_event_model.dart';
import '../../models/holiday_model.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import '../../utils/app_assets.dart';
import '../../utils/calendar_matrix_helper.dart';

/// 📦 ชิ้นส่วนเซลล์วันที่ตารางปฏิทิน 1:1 Square Day Cell
/// แบ่ง 4 Quadrants เต็มช่อง พร้อมเลขวันที่ Z-Index สูง
/// สกัดออกมาจาก CoreMasterCalendar ตาม Phase 2 Task 2.2.1
class DayCellWidget extends StatelessWidget {
  final CalendarDayCell cell;
  final bool isToday;
  final bool isSelected;
  final bool isSunday;
  final Holiday? holiday;
  final List<CalendarEvent> events;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const DayCellWidget({
    super.key,
    required this.cell,
    required this.isToday,
    required this.isSelected,
    required this.isSunday,
    this.holiday,
    required this.events,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Color textColor;
    if (!cell.isCurrentMonth) {
      textColor = colors.textDisabled;
    } else if (isSelected) {
      textColor = colors.accent;
    } else if (holiday != null || isSunday) {
      textColor = colors.textSecondary;
    } else {
      textColor = colors.textPrimary;
    }

    final List<CalendarEvent> dayEvents = cell.isCurrentMonth ? events : const [];

    // 🎨 รวมรายการ Badge ที่จะแสดงใน 4 Quadrants (Holiday + Todo Icons)
    final List<Widget> quadrantBadges = [];

    // 🛑 1. วันหยุดนักขัตฤกษ์ (ครอง 1 Quadrant เต็มช่อง)
    if (holiday != null && cell.isCurrentMonth) {
      quadrantBadges.add(
        SizedBox(
          width: 14,
          height: 14,
          child: SvgPicture.asset(
            AppAssets.marker.holidayStop,
            fit: BoxFit.contain,
          ),
        ),
      );
    }

    // 💼 2. ไอคอนจาก Todo List แต่ละรายการ (ขนาดใหญ่ เต็มตา)
    for (final event in dayEvents) {
      if (event.icon != null && event.icon!.isNotEmpty) {
        quadrantBadges.add(
          Text(
            event.icon!,
            style: const TextStyle(fontSize: 13, height: 1.0),
          ),
        );
      } else {
        // หากไม่มีไอคอน แสดงเป็นจุดสีขนาดชัดเจน
        quadrantBadges.add(
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: event.color,
              shape: BoxShape.circle,
            ),
          ),
        );
      }
    }

    // 🧩 กระจายไอคอนลง 4 Quadrants (Top-Left, Top-Right, Bottom-Left, Bottom-Right)
    final int totalBadges = quadrantBadges.length;
    Widget? slot1; // Top-Left
    Widget? slot2; // Top-Right
    Widget? slot3; // Bottom-Left
    Widget? slot4; // Bottom-Right

    if (totalBadges > 0) slot1 = quadrantBadges[0];
    if (totalBadges > 1) slot2 = quadrantBadges[1];
    if (totalBadges > 2) slot3 = quadrantBadges[2];

    if (totalBadges == 4) {
      slot4 = quadrantBadges[3];
    } else if (totalBadges > 4) {
      // ➕ ถ้าเกิน 4 รายการ แสดงป้ายตัวเลขซ้อนที่ Quadrant 4
      slot4 = Container(
        padding: const EdgeInsets.symmetric(horizontal: 3.5, vertical: 1.0),
        decoration: BoxDecoration(
          color: colors.accent,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Colors.white, width: 0.8),
        ),
        child: Text(
          '+${totalBadges - 3}',
          style: const TextStyle(
            fontFamily: 'Prompt',
            fontSize: 8,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            height: 1.0,
          ),
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        splashColor: colors.accent.withValues(alpha: 0.2),
        highlightColor: colors.accent.withValues(alpha: 0.1),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          margin: const EdgeInsets.all(1.0),
          decoration: const BoxDecoration(color: Colors.transparent),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // =========================================================
              // 🧩 ชั้นที่ 1 (Background): 4 Quadrants แบ่ง 4 ช่องเท่ากันเต็ม Cell
              // =========================================================
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: Column(
                    children: [
                      // แถวบน: Top-Left & Top-Right
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(child: Center(child: slot1 ?? const SizedBox.shrink())),
                            Expanded(child: Center(child: slot2 ?? const SizedBox.shrink())),
                          ],
                        ),
                      ),
                      // แถวล่าง: Bottom-Left & Bottom-Right
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(child: Center(child: slot3 ?? const SizedBox.shrink())),
                            Expanded(child: Center(child: slot4 ?? const SizedBox.shrink())),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // =========================================================
              // 🔢 ชั้นที่ 2 (Foreground / High Z-Index): ตัวเลขวันที่พร้อม Border สีพื้นหลัง (ไม่มีเงา)
              // =========================================================
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1.0),
                  decoration: BoxDecoration(
                    color: isToday
                        ? colors.accent
                        : colors.surface.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: colors.surface,
                      width: 2.0,
                    ),
                  ),
                  child: Text(
                    '${cell.date.day}',
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: isToday ? Colors.white : textColor,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}