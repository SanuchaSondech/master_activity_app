import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../utils/app_assets.dart';
import 'mini_calendar_item.dart';
import 'shelf_nameplate.dart';

import '../../models/calendar_shelf_item_model.dart';
export '../../models/calendar_shelf_item_model.dart';

/// 📦 Component รวมร่าง "ปฏิทิน + ป้ายชื่อ" ใน 1 ช่อง (พร้อม Squish & Bounce Micro-animation)
class CalendarShelfSlot extends StatefulWidget {
  final CalendarShelfItem item;
  final bool isSelected;
  final VoidCallback? onTap;
  final void Function([Rect? sourceRect])? onLongPress;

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
        final renderBox = context.findRenderObject() as RenderBox?;
        final rect = renderBox != null
            ? (renderBox.localToGlobal(Offset.zero) & renderBox.size)
            : null;
        widget.onLongPress?.call(rect);
      },
      child: AnimatedScale(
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
              // 📅 1. ตัวปฏิทินจิ๋ว + ขาตั้งไม้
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

/// ➕ Component ปุ่มไอคอนเล็ก ๆ รูปบวกสำหรับเพิ่มปฏิทินบนหิ้ง (Subtle Add Icon)
class AddCalendarShelfSlot extends StatefulWidget {
  final void Function([Rect? sourceRect])? onTap;

  const AddCalendarShelfSlot({
    super.key,
    this.onTap,
  });

  @override
  State<AddCalendarShelfSlot> createState() => _AddCalendarShelfSlotState();
}

class _AddCalendarShelfSlotState extends State<AddCalendarShelfSlot> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        HapticFeedback.lightImpact();
        final renderBox = context.findRenderObject() as RenderBox?;
        final rect = renderBox != null
            ? (renderBox.localToGlobal(Offset.zero) & renderBox.size)
            : null;
        widget.onTap?.call(rect);
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.90 : 1.0,
        duration: const Duration(milliseconds: 120),
        alignment: Alignment.center,
        child: SizedBox(
          width: 44,
          height: 108,
          child: Center(
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFFFFFDF7),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFE5DDD3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.add_rounded,
                  size: 20,
                  color: Color(0xFFE07A5F),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 🪵 คานหิ้งไม้วางปฏิทิน (Static Background Shelf)
/// วาดด้วย SVG และแยก Layer ด้วย RepaintBoundary เพื่อไม่ให้ถูก Re-render เมื่อข้อมูลปฏิทินโหลดหรืออัปเดต
class ShelfWoodBeam extends StatelessWidget {
  final double height;
  const ShelfWoodBeam({super.key, this.height = 50.0});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SvgPicture.asset(
        AppAssets.shelf.wood,
        height: height,
        fit: BoxFit.fill,
      ),
    );
  }
}

/// 📅 แถวของปฏิทินจิ๋วบนหิ้ง (Dynamic Calendar Row)
/// ห่อหุ้มด้วย RepaintBoundary แยกอิสระจากคานไม้ เพื่อให้ Re-render เฉพาะตัวปฏิทินเมื่อมีการเปลี่ยนแปลง
class ShelfCalendarRow extends StatelessWidget {
  final List<CalendarShelfItem> items;
  final Set<int> selectedIndices;
  final ValueChanged<int>? onToggleIndex;
  final void Function(int index, [Rect? sourceRect])? onLongPressIndex;
  final void Function([Rect? sourceRect])? onAddCalendar;
  final double spacing;

  const ShelfCalendarRow({
    super.key,
    required this.items,
    required this.selectedIndices,
    this.onToggleIndex,
    this.onLongPressIndex,
    this.onAddCalendar,
    this.spacing = 14.0,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ⚖️ ตัวถ่วงสมดุลซ้าย (Invisible Balancer) เพื่อให้ปฏิทินทั้ง 3 เล่มจัดกึ่งกลางหิ้งพอดี
              if (onAddCalendar != null)
                Visibility(
                  visible: false,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AddCalendarShelfSlot(),
                      SizedBox(width: spacing),
                    ],
                  ),
                ),

              for (int i = 0; i < items.length; i++) ...[
                if (i > 0) SizedBox(width: spacing),
                CalendarShelfSlot(
                  key: ValueKey(items[i].id ?? 'cal_$i'),
                  item: items[i],
                  isSelected: selectedIndices.contains(i),
                  onTap: () {
                    items[i].onTap?.call();
                    onToggleIndex?.call(i);
                  },
                  onLongPress: ([sourceRect]) {
                    items[i].onLongPress?.call();
                    onLongPressIndex?.call(i, sourceRect);
                  },
                ),
              ],

              // ➕ ปุ่มไอคอนเล็ก ๆ [+] เพิ่มปฏิทินบนหิ้ง (ต่อท้ายด้านขวา)
              if (onAddCalendar != null) ...[
                SizedBox(width: spacing),
                AddCalendarShelfSlot(onTap: onAddCalendar),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 🪵 Core Component หิ้งวางปฏิทิน (จัดกึ่งกลางตามเล่มปฏิทินจริง + ปุ่ม [+] ต่อท้ายด้านขวา)
/// รวมร่างคานหิ้งไม้และแถวปฏิทินเข้าด้วยกัน โดยแยก RepaintBoundary ชัดเจนในแต่ละส่วน
class CoreCalendarShelf extends StatelessWidget {
  final List<CalendarShelfItem> items;           // ลิสต์ของปฏิทินที่ต้องการวางบนหิ้ง
  final Set<int> selectedIndices;                 // เซ็ตของ index ปฏิทินที่กำลังเลือกอยู่
  final ValueChanged<int>? onToggleIndex;         // Callback เมื่อกดคลิกที่ปฏิทิน
  final void Function(int index, [Rect? sourceRect])? onLongPressIndex;      // Callback เมื่อแตะค้างที่ปฏิทิน
  final void Function([Rect? sourceRect])? onAddCalendar;              // Callback เมื่อกดปุ่ม [+] เพิ่มปฏิทิน
  final double spacing;                           // ระยะห่างระหว่างปฏิทินแต่ละอัน

  const CoreCalendarShelf({
    super.key,
    required this.items,
    required this.selectedIndices,
    this.onToggleIndex,
    this.onLongPressIndex,
    this.onAddCalendar,
    this.spacing = 14.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 125,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // 🪵 คานหิ้งไม้ SVG (แยก RepaintBoundary ไม่ต้องวาดใหม่เมื่อปฏิทินเปลี่ยน)
          const Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ShelfWoodBeam(),
          ),

          // 📅 แถวของปฏิทินจิ๋ว (แยก RepaintBoundary วาดใหม่เฉพาะเมื่อปฏิทินเปลี่ยน)
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: ShelfCalendarRow(
              items: items,
              selectedIndices: selectedIndices,
              onToggleIndex: onToggleIndex,
              onLongPressIndex: onLongPressIndex,
              onAddCalendar: onAddCalendar,
              spacing: spacing,
            ),
          ),
        ],
      ),
    );
  }
}
