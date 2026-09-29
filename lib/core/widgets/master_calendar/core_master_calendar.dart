import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/calendar_event_model.dart';
import '../../models/focus_canvas_element_model.dart';
import '../../models/holiday_model.dart';
import '../../theme/base/app_theme_colors_extension.dart';
import '../../utils/calendar_matrix_helper.dart';
import 'calendar_diary_focus_view.dart';
import 'calendar_header.dart';
import 'circular_reveal_transition.dart';
import 'day_cell_widget.dart';
import 'selection_frame_overlay.dart';

/// 📅 Core Master Calendar (แม่แบบ UI สำหรับปฏิทิน Matrix 7x6)
/// สลายชิ้นส่วนออกเป็น Composable Widgets ย่อยตาม Phase 2 Task 2.2
/// พร้อมระบบ Topmost Animated Selection Frame คำนวณระยะกระจัด (Displacement Animation)
/// ความเร็วแบบเร็วต้นช้าปลาย (Curves.easeOutCubic) + 4 Quadrants Full-Cell Icons
class CoreMasterCalendar extends StatefulWidget {
  final DateTime focusedMonth;                      // เดือนที่กำลังดู
  final DateTime selectedDate;                     // วันที่กำลังเลือก (Focus)
  final List<Holiday> holidays;                    // รายการวันหยุด
  final Map<int, Holiday>? holidayMap;             // Holiday Map Cache สำหรับ O(1) Lookup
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
    this.holidayMap,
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

  // 👈👉 ตัวแปรสำหรับตรวจจับระยะการปัดซ้าย-ขวาเพื่อเปลี่ยนเดือน
  double _horizontalDragDistance = 0.0;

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
        _animDurationMs = 0;
        _selectedRow = newRow;
        _selectedCol = newCol;
      } else if (newRow != _selectedRow || newCol != _selectedCol) {
        final double displacement = sqrt(
          pow(newCol - _selectedCol, 2) + pow(newRow - _selectedRow, 2),
        );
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
    HapticFeedback.mediumImpact();

    setState(() {
      _showDiary = true;
    });
    widget.onFocusModeChanged?.call(true);

    _revealController.forward(from: 0.0);
  }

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
    final List<CalendarDayCell> cells = CalendarMatrixHelper.generateMonthMatrix(
      widget.focusedMonth,
    );

    final int todayHash = CalendarMatrixHelper.toDateHash(DateTime.now());
    final int selectedHash = CalendarMatrixHelper.toDateHash(widget.selectedDate);
    final Map<int, Holiday> effectiveHolidayMap = widget.holidayMap ?? const {};
    final colors = context.colors;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border, width: 1.5),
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
              // 📅 ชั้นที่ 1: ปฏิทิน Matrix 7x6 ปกติ (รองรับ Fade Transition เมื่อเปลี่ยนเดือน)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: child,
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey('matrix_${widget.focusedMonth.year}_${widget.focusedMonth.month}'),
                  child: _buildMatrixView(
                    cells: cells,
                    todayHash: todayHash,
                    selectedHash: selectedHash,
                    holidayMap: effectiveHolidayMap,
                  ),
                ),
              ),

              // 📖 ชั้นที่ 2: Focus Mode ขยายวงกลมทึบด้วย CircularRevealTransition
              if (_showDiary && _diaryDate != null)
                CircularRevealTransition(
                  animation: _revealAnimation,
                  center: _revealCenter,
                  child: Container(
                    height: _measuredMatrixHeight,
                    color: colors.surface,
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

  Widget _buildMatrixView({
    required List<CalendarDayCell> cells,
    required int todayHash,
    required int selectedHash,
    required Map<int, Holiday> holidayMap,
  }) {
    final colors = context.colors;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: (_) {
        _horizontalDragDistance = 0.0;
      },
      onHorizontalDragUpdate: (details) {
        _horizontalDragDistance += details.delta.dx;
      },
      onHorizontalDragEnd: (details) {
        if (_showDiary) return;
        final velocity = details.primaryVelocity ?? 0.0;
        if (velocity < -120 || _horizontalDragDistance < -45) {
          // 👈 ปัดไปทางซ้าย -> ไปเดือนถัดไป (Next Month)
          HapticFeedback.lightImpact();
          widget.onNextMonth();
        } else if (velocity > 120 || _horizontalDragDistance > 45) {
          // 👉 ปัดไปทางขวา -> ไปเดือนก่อนหน้า (Previous Month)
          HapticFeedback.lightImpact();
          widget.onPreviousMonth();
        }
      },
      child: Padding(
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

          // 🗓️ 2. แถบชื่อวัน
          Row(
            children: List.generate(7, (index) {
              final isSunday = (index == 0);
              final isSaturday = (index == 6);
              final textColor = isSunday
                  ? colors.textSecondary
                  : isSaturday
                      ? colors.accent
                      : colors.textSecondary;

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
          Divider(height: 1, color: colors.border),
          const SizedBox(height: 3),

          // 📐 3. ตาราง Matrix 6 แถว x 7 คอลัมน์ พร้อมกรอบเลือกเลเยอร์บนสุด
          ValueListenableBuilder<int>(
            valueListenable: widget.eventStoreRevision,
            builder: (context, _, _) {
              return LayoutBuilder(
                builder: (context, matrixConstraints) {
                  final double cellWidth = matrixConstraints.maxWidth / 7.0;
                  final double cellHeight = cellWidth;

                  return SizedBox(
                    height: cellHeight * 6,
                    child: Stack(
                      children: [
                        // 🧱 ชั้นล่าง: ตาราง 42 ช่องวันที่ (DayCellWidget)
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
                                  final Holiday? holiday = holidayMap[cell.dateHash];
                                  final bool isSunday = (colIndex == 0);

                                  return SizedBox(
                                    width: cellWidth,
                                    height: cellHeight,
                                    child: Builder(
                                      builder: (cellContext) {
                                        return DayCellWidget(
                                          cell: cell,
                                          isToday: isToday,
                                          isSelected: isSelected,
                                          isSunday: isSunday,
                                          holiday: holiday,
                                          events: widget.getEventsForDate(cell.date),
                                          onTap: () {
                                            HapticFeedback.lightImpact();
                                            widget.onDateSelected(cell.date);
                                          },
                                          onLongPress: () => _triggerCircularReveal(cell.date, cellContext),
                                        );
                                      },
                                    ),
                                  );
                                }),
                              ),
                            );
                          }),
                        ),

                        // ✨ ชั้นบนสุด: SelectionFrameOverlay
                        SelectionFrameOverlay(
                          selectedCol: _selectedCol,
                          selectedRow: _selectedRow,
                          cellWidth: cellWidth,
                          cellHeight: cellHeight,
                          animDurationMs: _animDurationMs,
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
    ),
    );
  }
}
