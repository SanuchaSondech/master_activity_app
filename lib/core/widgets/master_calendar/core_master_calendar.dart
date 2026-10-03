import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/calendar_event_model.dart';
import '../../models/focus_canvas_element_model.dart';
import '../../models/holiday_model.dart';
import 'package:master_activity_app/core/theme/theme.dart';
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
    with TickerProviderStateMixin {
  // 📖 สถานะเปิดโหมด Focus
  bool _showDiary = false;
  DateTime? _diaryDate;
  double? _measuredMatrixHeight;

  // ⭕ ตัวควบคุมอนิเมชั่นวงกลมขยายตัว (Circular Expansion Animation)
  late AnimationController _revealController;
  late Animation<double> _revealAnimation;
  Offset _revealCenter = Offset.zero;

  // 🌊 Staggered Day Wave Animation Controller (คลื่นตัวเลข 6 แถว)
  late AnimationController _waveController;
  int _slideDirection = 1; // 1 = ไปข้างหน้า (ขวาไปซ้าย), -1 = ถอยหลัง (ซ้ายไปขวา)
  List<CalendarDayCell>? _oldCells;

  // 🎯 ตัวแปรสำหรับคำนวณตำแหน่งและระยะทางกระจัดของกรอบการเลือก (Topmost Animated Frame)
  int _selectedRow = 0;
  int _selectedCol = 0;
  int _animDurationMs = 220;

  // 👈👉 ตัวแปรสำหรับตรวจจับระยะการปัดซ้าย-ขวาเพื่อเปลี่ยนเดือน + Elastic Spring-back
  double _horizontalDragDistance = 0.0;
  double _dragOffset = 0.0;
  double _springBackStartOffset = 0.0;
  late AnimationController _springBackController;
  late Animation<double> _springBackAnimation;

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

    // 🌊 คลื่นตัวเลขทั้ง 6 แถว (รวมเวลา 345ms)
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 345),
    );
    _waveController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) {
          setState(() {
            _oldCells = null;
          });
        }
      }
    });

    // 🌀 ดีดกลับเมื่อปัดไม่ถึงระยะ (Spring-back Elastic Drag)
    _springBackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _springBackAnimation = CurvedAnimation(
      parent: _springBackController,
      curve: Curves.easeOutBack,
    )..addListener(() {
        if (_springBackController.isAnimating) {
          setState(() {
            _dragOffset = _springBackStartOffset * (1.0 - _springBackAnimation.value);
          });
        }
      });
    _springBackController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) {
          setState(() {
            _dragOffset = 0.0;
          });
        }
      }
    });

    _initSelectionPosition();
    widget.eventStoreRevision.addListener(_onRevisionChanged);
  }

  void _onRevisionChanged() {
    if (mounted) {
      setState(() {});
    }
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

    if (oldWidget.eventStoreRevision != widget.eventStoreRevision) {
      oldWidget.eventStoreRevision.removeListener(_onRevisionChanged);
      widget.eventStoreRevision.addListener(_onRevisionChanged);
    }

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

    if (monthChanged) {
      final bool isForward = widget.focusedMonth.isAfter(oldWidget.focusedMonth);
      _slideDirection = isForward ? 1 : -1;
      _oldCells = CalendarMatrixHelper.generateMonthMatrix(oldWidget.focusedMonth);
      _dragOffset = 0.0;
      _waveController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    widget.eventStoreRevision.removeListener(_onRevisionChanged);
    _revealController.dispose();
    _waveController.dispose();
    _springBackController.dispose();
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
              // 📅 ชั้นที่ 1: ปฏิทิน Matrix 7x6 ปกติ (กรอบ, Header, วันที่ อยู่นิ่งกับที่)
              _buildMatrixView(
                cells: cells,
                todayHash: todayHash,
                selectedHash: selectedHash,
                holidayMap: effectiveHolidayMap,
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
        if (_showDiary) return;
        _horizontalDragDistance = 0.0;
        _springBackController.stop();
      },
      onHorizontalDragUpdate: (details) {
        if (_showDiary) return;
        _horizontalDragDistance += details.delta.dx;
        setState(() {
          // Elastic drag ratio 0.3
          _dragOffset += details.delta.dx * 0.3;
          _dragOffset = _dragOffset.clamp(-50.0, 50.0);
        });
      },
      onHorizontalDragEnd: (details) {
        if (_showDiary) return;
        final velocity = details.primaryVelocity ?? 0.0;
        if (velocity < -120 || _horizontalDragDistance < -45) {
          // 👈 ปัดไปทางซ้าย -> ไปเดือนถัดไป (ขวาไปซ้าย)
          _slideDirection = 1;
          _dragOffset = 0.0;
          HapticFeedback.lightImpact();
          widget.onNextMonth();
        } else if (velocity > 120 || _horizontalDragDistance > 45) {
          // 👉 ปัดไปทางขวา -> ไปเดือนก่อนหน้า (ซ้ายไปขวา)
          _slideDirection = -1;
          _dragOffset = 0.0;
          HapticFeedback.lightImpact();
          widget.onPreviousMonth();
        } else {
          // หากระยะปัดไม่ถึง: สปริงดีดกลับตำแหน่งเดิม
          if (_dragOffset != 0.0) {
            _springBackStartOffset = _dragOffset;
            _springBackController.forward(from: 0.0);
          }
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 🏷️ 1. ส่วนหัวปฏิทิน (Header) อยู่นิ่งกับที่ ไม่สไลด์ทั้งแผ่น
            CalendarHeader(
              focusedMonth: widget.focusedMonth,
              onPreviousMonth: widget.onPreviousMonth,
              onNextMonth: widget.onNextMonth,
              onToday: widget.onToday,
              onMonthYearSelected: widget.onMonthYearSelected,
            ),

            const SizedBox(height: 6),

            // 🗓️ 2. แถบชื่อวัน (อา จ อ พ พฤ ศ ส) อยู่นิ่งกับที่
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

            // 📐 3. ตาราง Matrix 6 แถว x 7 คอลัมน์ (Staggered Day Wave + GPU Transitions)
            ValueListenableBuilder<int>(
              valueListenable: widget.eventStoreRevision,
              builder: (context, _, _) {
                return LayoutBuilder(
                  builder: (context, matrixConstraints) {
                    final double cellWidth = matrixConstraints.maxWidth / 7.0;
                    final double cellHeight = cellWidth;

                    return ClipRect(
                      child: Transform.translate(
                        offset: Offset(_dragOffset, 0),
                        child: SizedBox(
                          height: cellHeight * 6,
                          child: Stack(
                            children: [
                              // 🧱 ชั้นล่าง: ตาราง 42 ช่องวันที่ (DayCellWidget) พร้อมระบบ Staggered Day Wave
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(6, (rowIndex) {
                                  final currentRowWidget = _buildRowCells(
                                    cellsList: cells,
                                    rowIndex: rowIndex,
                                    cellWidth: cellWidth,
                                    cellHeight: cellHeight,
                                    todayHash: todayHash,
                                    selectedHash: selectedHash,
                                    holidayMap: holidayMap,
                                    isInteractive: true,
                                  );

                                  final oldRowWidget = (_waveController.isAnimating && _oldCells != null)
                                      ? _buildRowCells(
                                          cellsList: _oldCells!,
                                          rowIndex: rowIndex,
                                          cellWidth: cellWidth,
                                          cellHeight: cellHeight,
                                          todayHash: todayHash,
                                          selectedHash: selectedHash,
                                          holidayMap: holidayMap,
                                          isInteractive: false,
                                        )
                                      : null;

                                  return _buildStaggeredRow(
                                    rowIndex: rowIndex,
                                    currentRow: currentRowWidget,
                                    oldRow: oldRowWidget,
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
                        ),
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

  /// 🧱 สร้างแถวเซลล์วันที่ 7 วันสำหรับ 1 แถว
  Widget _buildRowCells({
    required List<CalendarDayCell> cellsList,
    required int rowIndex,
    required double cellWidth,
    required double cellHeight,
    required int todayHash,
    required int selectedHash,
    required Map<int, Holiday> holidayMap,
    required bool isInteractive,
  }) {
    return SizedBox(
      height: cellHeight,
      child: Row(
        children: List.generate(7, (colIndex) {
          final cellIndex = rowIndex * 7 + colIndex;
          if (cellIndex >= cellsList.length) {
            return SizedBox(width: cellWidth, height: cellHeight);
          }
          final cell = cellsList[cellIndex];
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
                  onTap: isInteractive
                      ? () {
                          HapticFeedback.lightImpact();
                          widget.onDateSelected(cell.date);
                        }
                      : () {},
                  onLongPress: isInteractive
                      ? () => _triggerCircularReveal(cell.date, cellContext)
                      : () {},
                );
              },
            ),
          );
        }),
      ),
    );
  }

  /// 🌊 Component ควบคุมแถวตัวเลขแบบมี Stagger Delay (Cascade Staggered Wave)
  Widget _buildStaggeredRow({
    required int rowIndex,
    required Widget currentRow,
    Widget? oldRow,
  }) {
    if (!_waveController.isAnimating || oldRow == null) {
      return currentRow;
    }

    // ช่วงเวลา Stagger: ทีละแถวห่างกัน 25ms, ระยะเวลาต่อแถว 220ms (จากเวลารวม 345ms)
    final double startMs = rowIndex * 25.0;
    final double endMs = (startMs + 220.0).clamp(0.0, 345.0);
    final double startInterval = (startMs / 345.0).clamp(0.0, 1.0);
    final double endInterval = (endMs / 345.0).clamp(0.0, 1.0);

    // 🌟 แถวเดือนใหม่สไลด์เข้ามา (New Row: Slide In + Fade In)
    final newRowCurve = CurvedAnimation(
      parent: _waveController,
      curve: Interval(startInterval, endInterval, curve: Curves.easeOutBack),
    );
    final newSlide = Tween<Offset>(
      begin: Offset(_slideDirection * 0.4, 0.0),
      end: Offset.zero,
    ).animate(newRowCurve);

    final newFade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _waveController,
      curve: Interval(startInterval, (startInterval + 0.35).clamp(0.0, 1.0), curve: Curves.easeIn),
    ));

    // 💨 แถวเดือนเก่าสไลด์ออกไป (Old Row: Slide Out + Fade Out)
    final double oldFadeEnd = (startInterval + 0.35).clamp(0.0, 1.0);
    final oldRowCurve = CurvedAnimation(
      parent: _waveController,
      curve: Interval(startInterval, oldFadeEnd, curve: Curves.easeIn),
    );
    final oldSlide = Tween<Offset>(
      begin: Offset.zero,
      end: Offset(-_slideDirection * 0.4, 0.0),
    ).animate(oldRowCurve);

    final oldFade = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(oldRowCurve);

    return SizedBox(
      height: currentRow is SizedBox ? currentRow.height : null,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          SlideTransition(
            position: oldSlide,
            child: FadeTransition(
              opacity: oldFade,
              child: IgnorePointer(child: oldRow),
            ),
          ),
          SlideTransition(
            position: newSlide,
            child: FadeTransition(
              opacity: newFade,
              child: currentRow,
            ),
          ),
        ],
      ),
    );
  }
}