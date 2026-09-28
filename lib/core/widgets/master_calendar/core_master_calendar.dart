import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../models/calendar_event_model.dart';
import '../../models/focus_canvas_element_model.dart';
import '../../models/holiday_model.dart';
import '../../services/holiday_service.dart';
import '../../utils/app_assets.dart';
import '../../utils/calendar_matrix_helper.dart';
import 'calendar_diary_focus_view.dart';
import 'calendar_header.dart';

/// 📅 Core Master Calendar (แม่แบบ UI สำหรับปฏิทิน Matrix 7x6)
/// พร้อมระบบ Topmost Animated Selection Frame คำนวณระยะกระจัด (Displacement Animation)
/// ความเร็วแบบเร็วต้นช้าปลาย (Curves.easeOutCubic) + 4 Quadrants Full-Cell Icons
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
  final ValueChanged<bool>? onDraggingChanged;
  final Future<List<FocusCanvasElement>> Function(DateTime date)? onLoadFocusElements;
  final void Function(DateTime date, List<FocusCanvasElement> elements)? onSaveFocusElements;
  final void Function(String elementId)? onDeleteFocusElement;
  final List<CalendarEvent> Function(DateTime date) getEventsForDate;
  final ValueNotifier<int> eventStoreRevision;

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
    this.onDraggingChanged,
    this.onLoadFocusElements,
    this.onSaveFocusElements,
    this.onDeleteFocusElement,
    required this.getEventsForDate,
    required this.eventStoreRevision,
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

  // 🎯 ตัวแปรสำหรับคำนวณตำแหน่งและระยะทางกระจัดของกรอบการเลือก (Topmost Animated Frame)
  int _selectedRow = 0;
  int _selectedCol = 0;
  int _animDurationMs = 220;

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

    _initSelectionPosition();
  }

  void _initSelectionPosition() {
    final cells = CalendarMatrixHelper.generateMonthMatrix(widget.focusedMonth);
    final int selectedHash = CalendarMatrixHelper.toDateHash(widget.selectedDate);
    final int index = cells.indexWhere((c) => c.dateHash == selectedHash);
    if (index != -1) {
      _selectedRow = index ~/ 7;
      _selectedCol = index % 7;
    }
  }

  @override
  void didUpdateWidget(covariant CoreMasterCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);

    final bool monthChanged = oldWidget.focusedMonth.year != widget.focusedMonth.year ||
        oldWidget.focusedMonth.month != widget.focusedMonth.month;

    final cells = CalendarMatrixHelper.generateMonthMatrix(widget.focusedMonth);
    final int selectedHash = CalendarMatrixHelper.toDateHash(widget.selectedDate);
    final int index = cells.indexWhere((c) => c.dateHash == selectedHash);

    if (index != -1) {
      final int newRow = index ~/ 7;
      final int newCol = index % 7;

      if (monthChanged) {
        // เมื่อเปลี่ยนเดือน ปรับตำแหน่งทันทีโดยไม่สไลด์ข้ามจอ
        _animDurationMs = 0;
        _selectedRow = newRow;
        _selectedCol = newCol;
      } else if (newRow != _selectedRow || newCol != _selectedCol) {
        // 📐 คำนวณระยะทางกระจัด (2D Euclidean Displacement): d = sqrt(Δx² + Δy²)
        final double displacement = sqrt(
          pow(newCol - _selectedCol, 2) + pow(newRow - _selectedRow, 2),
        );

        // ⚡ คำนวณเวลาการเคลื่อนที่ให้เหมาะสมกับระยะทาง (เร็วต้นช้าปลาย)
        _animDurationMs = (160 + displacement * 35).clamp(160, 360).toInt();
        _selectedRow = newRow;
        _selectedCol = newCol;
      }
    }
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
    // 🧮 คำนวณ Matrix 42 ช่อง (7x6) และ Pre-cache Hash (Time Complexity: O(1))
    final List<CalendarDayCell> cells = CalendarMatrixHelper.generateMonthMatrix(
      widget.focusedMonth,
    );

    final int todayHash = CalendarMatrixHelper.toDateHash(DateTime.now());
    final int selectedHash = CalendarMatrixHelper.toDateHash(widget.selectedDate);
    final Map<int, Holiday> holidayMap = HolidayService.instance.getHolidayHashMap(widget.focusedMonth.year);

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDF7),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5DDD3), width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // 📅 ชั้นที่ 1: ปฏิทิน Matrix 7x6 ปกติ
              _buildMatrixView(
                cells: cells,
                todayHash: todayHash,
                selectedHash: selectedHash,
                holidayMap: holidayMap,
              ),

              // 📖 ชั้นที่ 2: Focus Mode ขยายวงกลมทึบด้วย Circular Reveal
              if (_showDiary && _diaryDate != null)
                AnimatedBuilder(
                  animation: _revealAnimation,
                  builder: (context, child) {
                    return ClipPath(
                      clipper: _CircularRevealClipper(
                        center: _revealCenter,
                        fraction: _revealAnimation.value,
                      ),
                      child: child,
                    );
                  },
                  child: Container(
                    height: _measuredMatrixHeight,
                    color: const Color(0xFFFFFDF7),
                    child: CalendarDiaryFocusView(
                      key: widget.focusCanvasKey,
                      date: _diaryDate!,
                      onClose: closeFocusMode,
                      onElementCountChanged: widget.onElementCountChanged,
                      onSelectionChanged: widget.onSelectionChanged,
                      onDragOverBottomZone: widget.onDragOverBottomZone,
                      onDraggingChanged: widget.onDraggingChanged,
                      onLoadFocusElements: widget.onLoadFocusElements,
                      onSaveFocusElements: widget.onSaveFocusElements,
                      onDeleteFocusElement: widget.onDeleteFocusElement,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// 🗓️ สร้างมุมมองตาราง Matrix 7x6 พร้อม Topmost Animated Selection Frame
  Widget _buildMatrixView({
    required List<CalendarDayCell> cells,
    required int todayHash,
    required int selectedHash,
    required Map<int, Holiday> holidayMap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 🏷️ 1. ส่วนหัวปฏิทิน (Header)
          CalendarHeader(
            focusedMonth: widget.focusedMonth,
            onPreviousMonth: widget.onPreviousMonth,
            onNextMonth: widget.onNextMonth,
            onToday: widget.onToday,
            onMonthYearSelected: widget.onMonthYearSelected,
          ),

          const SizedBox(height: 6),

          // 🗓️ 2. แถบชื่อวัน (อา. จ. อ. พ. พฤ. ศ. ส.)
          Row(
            children: List.generate(7, (index) {
              final isSunday = (index == 0);
              final isSaturday = (index == 6);
              final textColor = isSunday
                  ? const Color(0xFF8A817C)
                  : isSaturday
                      ? const Color(0xFFE07A5F)
                      : const Color(0xFF8D99AE);

              return Expanded(
                child: Center(
                  child: Text(
                    CalendarMatrixHelper.thaiWeekdaysShort[index],
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 3),
          const Divider(height: 1, color: Color(0xFFF0ECE3)),
          const SizedBox(height: 3),

          // 📐 3. ตาราง Matrix 6 แถว x 7 คอลัมน์ พร้อมกรอบเลือกเลเยอร์บนสุด (Topmost Layer)
          ValueListenableBuilder<int>(
            valueListenable: widget.eventStoreRevision,
            builder: (context, _, _) {
              return LayoutBuilder(
                builder: (context, matrixConstraints) {
                  final double cellWidth = matrixConstraints.maxWidth / 7.0;
                  final double cellHeight = cellWidth; // 1:1 AspectRatio

                  return SizedBox(
                    height: cellHeight * 6,
                    child: Stack(
                      children: [
                        // 🧱 ชั้นล่าง: ตาราง 42 ช่องวันที่
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(6, (rowIndex) {
                            return SizedBox(
                              height: cellHeight,
                              child: Row(
                                children: List.generate(7, (colIndex) {
                                  final cellIndex = rowIndex * 7 + colIndex;
                                  final cell = cells[cellIndex];

                                  final bool isToday = (cell.dateHash == todayHash);
                                  final bool isSelected = (cell.dateHash == selectedHash);
                                  final Holiday? holiday = holidayMap[cell.dateHash] ??
                                      HolidayService.instance.getHolidayForDate(cell.date, widget.holidays);
                                  final bool isSunday = (colIndex == 0);

                                  return SizedBox(
                                    width: cellWidth,
                                    height: cellHeight,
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
                                  );
                                }),
                              ),
                            );
                          }),
                        ),

                        // ✨ ชั้นบนสุด (Topmost Layer): กรอบการเลือกที่เคลื่อนที่ด้วยระยะทางกระจัด (Displacement Animation)
                        AnimatedPositioned(
                          duration: Duration(milliseconds: _animDurationMs),
                          curve: Curves.easeOutCubic, // 🚀 เร็วต้น ช้าปลาย
                          left: _selectedCol * cellWidth,
                          top: _selectedRow * cellHeight,
                          width: cellWidth,
                          height: cellHeight,
                          child: IgnorePointer(
                            child: Container(
                              margin: const EdgeInsets.all(1.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE07A5F).withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFFE07A5F),
                                  width: 2.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFE07A5F).withValues(alpha: 0.15),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  /// 📦 สร้างแต่ละช่องวันที่ (1:1 Square Day Cell แบ่ง 4 Quadrants เต็มช่อง + เลขวันที่ Z-Index สูง)
  Widget _buildDayCell({
    required BuildContext cellContext,
    required CalendarDayCell cell,
    required bool isToday,
    required bool isSelected,
    required bool isSunday,
    Holiday? holiday,
  }) {
    Color textColor;
    if (!cell.isCurrentMonth) {
      textColor = const Color(0xFFC7BEB5);
    } else if (isSelected) {
      textColor = const Color(0xFFE07A5F);
    } else if (holiday != null || isSunday) {
      textColor = const Color(0xFF8A817C);
    } else {
      textColor = const Color(0xFF3D405B);
    }

    // 🎯 ดึงรายการ Event ของวันจาก DataSource ผ่าน Parameter
    final List<CalendarEvent> dayEvents = cell.isCurrentMonth
        ? widget.getEventsForDate(cell.date)
        : const [];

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
          color: const Color(0xFFE07A5F),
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
        splashColor: const Color(0xFFE07A5F).withValues(alpha: 0.2),
        highlightColor: const Color(0xFFE07A5F).withValues(alpha: 0.1),
        onTap: () {
          HapticFeedback.lightImpact();
          widget.onDateSelected(cell.date);
        },
        onLongPress: () => _triggerCircularReveal(cell.date, cellContext),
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
                    // สีพื้นหลังและ Border สีเดียวกับพื้นหลังปฏิทิน (#FFFDF7) ป้องกันการถูกไอคอนกลืน
                    color: isToday
                        ? const Color(0xFFE07A5F)
                        : const Color(0xFFFFFDF7).withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: const Color(0xFFFFFDF7),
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
    final double d1 = sqrt(center.dx * center.dx + center.dy * center.dy);
    final double d2 = sqrt(pow(size.width - center.dx, 2) + center.dy * center.dy);
    final double d3 = sqrt(center.dx * center.dx + pow(size.height - center.dy, 2));
    final double d4 = sqrt(pow(size.width - center.dx, 2) + pow(size.height - center.dy, 2));
    return max(max(d1, d2), max(d3, d4));
  }

  @override
  bool shouldReclip(_CircularRevealClipper oldClipper) =>
      oldClipper.fraction != fraction || oldClipper.center != center;
}
