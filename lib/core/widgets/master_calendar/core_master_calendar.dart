import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../models/holiday_model.dart';
import '../../services/holiday_service.dart';
import '../../utils/app_assets.dart';
import '../../utils/calendar_matrix_helper.dart';
import 'calendar_diary_focus_view.dart';
import 'calendar_header.dart';

/// 📅 Core Master Calendar (แม่แบบ UI สำหรับปฏิทิน Matrix 7x6)
/// พร้อมระบบ Circular Reveal Transition (วงกลมทึบสีพื้นหลังขยายจาก 1px สู่เต็มพื้นที่)
class CoreMasterCalendar extends StatefulWidget {
  final DateTime focusedMonth;                      // เดือนที่กำลังดู
  final DateTime selectedDate;                     // วันที่กำลังเลือก (Focus)
  final List<Holiday> holidays;                    // รายการวันหยุด
  final VoidCallback onPreviousMonth;              // คำสั่งเมื่อกด <
  final VoidCallback onNextMonth;                  // คำสั่งเมื่อกด >
  final VoidCallback onToday;                      // คำสั่งเมื่อกด Today
  final ValueChanged<DateTime> onMonthYearSelected;// คำสั่งเมื่อเลือกจาก Modal
  final ValueChanged<DateTime> onDateSelected;     // คำสั่งเมื่อแตะเลือกวันที่ในตาราง
  final ValueChanged<DateTime>? onDateLongPressed; // คำสั่งเมื่อแตะค้างที่วันที่ในตาราง
  final ValueChanged<bool>? onFocusModeChanged;    // แจ้งเตือนเมื่อเข้า/ออกจาก Focus Mode
  final GlobalKey<CalendarDiaryFocusViewState>? focusCanvasKey;
  final ValueChanged<int>? onElementCountChanged;
  final ValueChanged<String?>? onSelectionChanged;
  final ValueChanged<bool>? onDragOverBottomZone;

  const CoreMasterCalendar({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    this.holidays = const [],
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onToday,
    required this.onMonthYearSelected,
    required this.onDateSelected,
    this.onDateLongPressed,
    this.onFocusModeChanged,
    this.focusCanvasKey,
    this.onElementCountChanged,
    this.onSelectionChanged,
    this.onDragOverBottomZone,
  });

  @override
  State<CoreMasterCalendar> createState() => CoreMasterCalendarState();
}

class CoreMasterCalendarState extends State<CoreMasterCalendar>
    with SingleTickerProviderStateMixin {
  // 📖 สถานะเปิดโหมด Focus
  bool _showDiary = false;
  DateTime? _diaryDate;
  double? _measuredMatrixHeight;

  // ⭕ ตัวควบคุมอนิเมชั่นวงกลมขยายตัว (Circular Expansion Animation)
  late AnimationController _revealController;
  late Animation<double> _revealAnimation;
  Offset _revealCenter = Offset.zero;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _revealAnimation = CurvedAnimation(
      parent: _revealController,
      curve: Curves.fastOutSlowIn,
      reverseCurve: Curves.fastOutSlowIn,
    );
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  /// ⭕ เริ่มอนิเมชั่นวงกลมทึบขยายตัวจากจุดศูนย์กลางของช่องที่แตะค้าง
  void _triggerCircularReveal(DateTime date, BuildContext cellContext) {
    final RenderBox? cardBox = context.findRenderObject() as RenderBox?;
    final RenderBox? cellBox = cellContext.findRenderObject() as RenderBox?;

    if (cardBox != null && cellBox != null) {
      final cellGlobalPos = cellBox.localToGlobal(Offset.zero);
      final localPos = cardBox.globalToLocal(cellGlobalPos);
      _revealCenter = Offset(
        localPos.dx + cellBox.size.width / 2,
        localPos.dy + cellBox.size.height / 2,
      );
      _measuredMatrixHeight = cardBox.size.height - 20;
    } else {
      _revealCenter = const Offset(150, 150);
      _measuredMatrixHeight = 350;
    }

    _diaryDate = date;
    widget.onDateLongPressed?.call(date);
    HapticFeedback.mediumImpact(); // 📳 สั่นตอบสนองเมื่อแตะค้างเข้าสู่ Focus Mode

    setState(() {
      _showDiary = true;
    });
    widget.onFocusModeChanged?.call(true);

    _revealController.forward(from: 0.0);
  }

  /// ↩️ ปิดโหมด Focus โดยหดวงกลมกลับเข้าสู่จุดเดิม (Reverse Reveal)
  void closeFocusMode() {
    _revealController.reverse().then((_) {
      if (mounted) {
        setState(() {
          _showDiary = false;
        });
        widget.onFocusModeChanged?.call(false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<CalendarDayCell> cells =
        CalendarMatrixHelper.generateMonthMatrix(widget.focusedMonth);
    final DateTime today = DateTime.now();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7), // กระดาษโทนอุ่น (Warm Off-White)
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5DDD3), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(10.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            // ===============================================================
            // 📅 1. เลเยอร์พื้นหลัง: ตารางปฏิทิน 7x6 Matrix
            // ===============================================================
            _buildMatrixCalendar(cells, today),

            // ===============================================================
            // ⭕ 2. เลเยอร์หน้า Focus: วงกลมทึบสีเดียวกับพื้นหลังขยายจาก 1px จนเต็มพื้นที่
            // ===============================================================
            if (_showDiary || _revealController.isAnimating)
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _revealAnimation,
                  child: Container(
                    color: const Color(0xFFFFFDF7), // สีทึบเดียวกับพื้นหลังปฏิทิน
                    child: CalendarDiaryFocusView(
                      key: widget.focusCanvasKey,
                      date: _diaryDate ?? widget.selectedDate,
                      height: _measuredMatrixHeight ?? 350,
                      onClose: closeFocusMode,
                      onElementCountChanged: widget.onElementCountChanged,
                      onSelectionChanged: widget.onSelectionChanged,
                      onDragOverBottomZone: widget.onDragOverBottomZone,
                    ),
                  ),
                  builder: (context, child) {
                    return ClipPath(
                      clipper: _CircularRevealClipper(
                        center: _revealCenter,
                        fraction: _revealAnimation.value,
                      ),
                      child: child,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 📐 สร้างตารางปฏิทิน 7x6 Matrix (สัดส่วน 1:1 สี่เหลี่ยมจัตุรัสทุกช่อง) - 🚀 O(1) Lookups
  Widget _buildMatrixCalendar(List<CalendarDayCell> cells, DateTime today) {
    // ⚡ คำนวณ Hash ครั้งเดียวสำหรับทั้ง 42 ช่อง (ลด Big-O และประหยัด CPU)
    final int todayHash = CalendarMatrixHelper.toDateHash(today);
    final int selectedHash = CalendarMatrixHelper.toDateHash(widget.selectedDate);
    final Map<int, Holiday> holidayMap = HolidayService.instance.getHolidayHashMap(
      widget.focusedMonth.year,
      widget.holidays,
    );

    return RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 📌 1. Header (< เดือน ปี >, ปุ่ม Today, ปุ่มเลือกวัน)
          CalendarHeader(
            focusedMonth: widget.focusedMonth,
            onPreviousMonth: widget.onPreviousMonth,
            onNextMonth: widget.onNextMonth,
            onToday: widget.onToday,
            onMonthYearSelected: widget.onMonthYearSelected,
          ),

          const SizedBox(height: 4),

          // 🗓️ 2. แถวชื่อวันในสัปดาห์
          Row(
            children: List.generate(7, (index) {
              final isSunday = (index == 0);
              final isSaturday = (index == 6);

              return Expanded(
                child: Center(
                  child: Text(
                    CalendarMatrixHelper.thaiWeekdaysShort[index],
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: isSunday
                          ? const Color(0xFFE07A5F)
                          : isSaturday
                              ? const Color(0xFF81B29A)
                              : const Color(0xFF8D99AE),
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 3),
          const Divider(height: 1, color: Color(0xFFF0ECE3)),
          const SizedBox(height: 3),

          // 📐 3. ตาราง Matrix 6 แถว x 7 คอลัมน์ (ทุกช่อง 1:1 สี่เหลี่ยมจัตุรัส)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(6, (rowIndex) {
              return Row(
                children: List.generate(7, (colIndex) {
                  final cellIndex = rowIndex * 7 + colIndex;
                  final cell = cells[cellIndex];

                  // 🚀 O(1) Fast Integer Comparison & Hash Lookup
                  final bool isToday = (cell.dateHash == todayHash);
                  final bool isSelected = (cell.dateHash == selectedHash);
                  final Holiday? holiday = holidayMap[cell.dateHash];
                  final bool isSunday = (colIndex == 0);

                  return Expanded(
                    child: AspectRatio(
                      aspectRatio: 1.0,
                      child: Builder(
                        builder: (cellContext) {
                          return _buildDayCell(
                            cellContext: cellContext,
                            cell: cell,
                            isToday: isToday,
                            isSelected: isSelected,
                            isSunday: isSunday,
                            holiday: holiday,
                          );
                        },
                      ),
                    ),
                  );
                }),
              );
            }),
          ),
        ],
      ),
    );
  }

  /// 📦 สร้างแต่ละช่องวันที่ (1:1 Square Day Cell)
  Widget _buildDayCell({
    required BuildContext cellContext,
    required CalendarDayCell cell,
    required bool isToday,
    required bool isSelected,
    required bool isSunday,
    Holiday? holiday,
  }) {
    BoxDecoration cellDecoration;
    if (isSelected) {
      cellDecoration = BoxDecoration(
        color: const Color(0xFFFFF8F5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFFE07A5F),
          width: 1.5,
        ),
      );
    } else {
      cellDecoration = const BoxDecoration(color: Colors.transparent);
    }

    Color textColor;
    if (!cell.isCurrentMonth) {
      textColor = const Color(0xFFC7BEB5);
    } else if (isSelected) {
      textColor = const Color(0xFFE07A5F);
    } else if (holiday != null || isSunday) {
      textColor = const Color(0xFFD64545);
    } else {
      textColor = const Color(0xFF3D405B);
    }

    Widget numberWidget;
    if (isToday) {
      numberWidget = Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.0),
        decoration: BoxDecoration(
          color: const Color(0xFFE07A5F),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          '${cell.date.day}',
          style: const TextStyle(
            fontFamily: 'Prompt',
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
    } else {
      numberWidget = Text(
        '${cell.date.day}',
        style: TextStyle(
          fontFamily: 'Prompt',
          fontSize: 12,
          fontWeight: (isSelected || holiday != null)
              ? FontWeight.bold
              : FontWeight.w500,
          color: textColor,
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        splashColor: const Color(0xFFE07A5F).withValues(alpha: 0.2),
        highlightColor: const Color(0xFFE07A5F).withValues(alpha: 0.1),
        onTap: () => widget.onDateSelected(cell.date),
        onLongPress: () => _triggerCircularReveal(cell.date, cellContext),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.all(1.0),
          decoration: cellDecoration,
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              numberWidget,
              const SizedBox(height: 1),
              if (holiday != null && cell.isCurrentMonth)
                SizedBox(
                  width: 9,
                  height: 9,
                  child: SvgPicture.asset(
                    AppAssets.holidayStopSvg,
                    fit: BoxFit.contain,
                  ),
                )
              else
                const SizedBox(height: 9),
            ],
          ),
        ),
      ),
    );
  }
}

/// ⭕ CustomClipper สำหรับสร้างวงกลมทึบขยายตัว (Circular Reveal Path)
class _CircularRevealClipper extends CustomClipper<Path> {
  final Offset center;
  final double fraction;

  _CircularRevealClipper({
    required this.center,
    required this.fraction,
  });

  @override
  Path getClip(Size size) {
    final path = Path();
    if (fraction <= 0.0) {
      path.addOval(Rect.fromCircle(center: center, radius: 1.0));
      return path;
    }

    final double maxRadius = _calcMaxRadius(center, size);
    final double currentRadius = 1.0 + (maxRadius - 1.0) * fraction;

    path.addOval(Rect.fromCircle(center: center, radius: currentRadius));
    return path;
  }

  double _calcMaxRadius(Offset center, Size size) {
    final double dx = max(center.dx, size.width - center.dx);
    final double dy = max(center.dy, size.height - center.dy);
    return sqrt(dx * dx + dy * dy);
  }

  @override
  bool shouldReclip(covariant _CircularRevealClipper oldClipper) {
    return oldClipper.fraction != fraction || oldClipper.center != center;
  }
}
