import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../models/calendar_style.dart';
import '../../utils/app_assets.dart';
import 'mini_calendar_item.dart';
import 'shelf_nameplate.dart';

/// 📌 คลาสเก็บข้อมูลของปฏิทินแต่ละอันบนหิ้ง (Core Data Model)
class CalendarShelfItem {
  final CalendarStyle style;    // สไตล์ของปฏิทิน (เช่น basic1, basic2)
  final String title;           // ข้อความบนป้ายชื่อ
  final Color? headerColor;     // สีแถบด้านบน (ถ้าไม่ใส่จะใช้สีเริ่มต้นของสไตล์)
  final String? customStandSvg; // ขาตั้งไม้พิเศษ (ถ้าไม่ใส่จะใช้ขาตั้งเริ่มต้น)
  final VoidCallback? onTap;    // คำสั่งพิเศษเมื่อกดคลิก
  final VoidCallback? onLongPress; // คำสั่งเมื่อแตะค้าง (Long Press)

  const CalendarShelfItem({
    required this.style,
    required this.title,
    this.headerColor,
    this.customStandSvg,
    this.onTap,
    this.onLongPress,
  });

  CalendarShelfItem copyWith({
    CalendarStyle? style,
    String? title,
    Color? headerColor,
    String? customStandSvg,
    VoidCallback? onTap,
    VoidCallback? onLongPress,
  }) {
    return CalendarShelfItem(
      style: style ?? this.style,
      title: title ?? this.title,
      headerColor: headerColor ?? this.headerColor,
      customStandSvg: customStandSvg ?? this.customStandSvg,
      onTap: onTap ?? this.onTap,
      onLongPress: onLongPress ?? this.onLongPress,
    );
  }
}

/// 📦 Component รวมร่าง "ปฏิทิน + ป้ายชื่อ" ใน 1 ช่อง (พร้อม Squish & Bounce Micro-animation)
/// ⚡ Performance: O(1) Time / O(1) Memory บน GPU Layer
class CalendarShelfSlot extends StatefulWidget {
  final CalendarShelfItem item;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const CalendarShelfSlot({
    super.key,
    required this.item,
    this.isSelected = false,
    this.onTap,
    this.onLongPress,
  });

  @override
  State<CalendarShelfSlot> createState() => _CalendarShelfSlotState();
}

class _CalendarShelfSlotState extends State<CalendarShelfSlot> {
  // สถานะตรวจจับการกดแช่ชั่วพริบตา (Tactile Press Feel)
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      onLongPress: () {
        HapticFeedback.mediumImpact();
        widget.onLongPress?.call();
      },
      child: AnimatedScale(
        // จังหวะกดนิ้วลงไปจะยุบตัว 0.94 (Squish) ปล่อยนิ้วจะเด้งสปริง (Spring Bounce)
        scale: _isPressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeInOut,
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: 72,
          height: 108,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // 📅 1. ตัวปฏิทินจิ๋ว + ขาตั้งไม้ (ลอยอยู่ด้านบน)
              Positioned(
                top: 5,
                child: MiniCalendarItem(
                  style: widget.item.style,
                  headerColor: widget.item.headerColor,
                  customStandSvg: widget.item.customStandSvg,
                  isSelected: widget.isSelected,
                ),
              ),

              // 🏷️ 2. ป้ายชื่อไม้ (ติดอยู่ที่หน้าตัดของคานหิ้ง)
              Positioned(
                bottom: 17,
                child: ShelfNameplate(
                  title: widget.item.title,
                  isSelected: widget.isSelected,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 🪵 Core Component หิ้งวางปฏิทิน (รองรับ Multi-Select เลือกดูพร้อมกันหลายปฏิทินได้)
class CoreCalendarShelf extends StatelessWidget {
  final List<CalendarShelfItem> items;           // ลิสต์ของปฏิทินที่ต้องการวางบนหิ้ง
  final Set<int> selectedIndices;                 // เซ็ตของ index ปฏิทินที่กำลังเลือกอยู่ (เช่น {0, 1})
  final ValueChanged<int>? onToggleIndex;         // Callback เมื่อกดคลิกที่ปฏิทิน (เพื่อเปิด/ปิดการเลือก)
  final ValueChanged<int>? onLongPressIndex;      // Callback เมื่อแตะค้างที่ปฏิทิน (เปิดโหมดแก้ไข)
  final double spacing;                           // ระยะห่างระหว่างปฏิทินแต่ละอัน

  const CoreCalendarShelf({
    super.key,
    required this.items,
    required this.selectedIndices,
    this.onToggleIndex,
    this.onLongPressIndex,
    this.spacing = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 125,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // 🪵 คานหิ้งไม้ SVG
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

          // 📅 แถวของปฏิทินจิ๋วแต่ละช่อง (รองรับ Multi-Select & Long Press)
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  if (i > 0) SizedBox(width: spacing),
                  CalendarShelfSlot(
                    item: items[i],
                    isSelected: selectedIndices.contains(i),
                    onTap: () {
                      items[i].onTap?.call();
                      onToggleIndex?.call(i);
                    },
                    onLongPress: () {
                      items[i].onLongPress?.call();
                      onLongPressIndex?.call(i);
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
