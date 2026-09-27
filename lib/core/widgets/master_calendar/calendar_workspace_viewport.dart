import 'package:flutter/material.dart';
import '../../../features/calendar/presentation/widgets/calendar_details_section.dart';
import '../../../features/calendar/presentation/widgets/calendar_shelf.dart';
import '../../../features/calendar/presentation/widgets/focus_toolbox_dock.dart';
import '../../../features/calendar/presentation/widgets/master_calendar.dart';
import '../../models/focus_canvas_element_model.dart';
import 'calendar_diary_focus_view.dart';

/// 📱 Single-Screen Dynamic Workspace Viewport
/// คอมโพเนนต์เบื้องหลังระดับ Core ที่จัดการทั้ง 3 ส่วนของปฏิทินและอนิเมชั่นทั้งหมด
/// 🚀 ออปติไมซ์ 60-120fps Smoothness ด้วย RepaintBoundary & Paint Layer Isolation
class CalendarWorkspaceViewport extends StatefulWidget {
  final DateTime? initialDate;
  final ValueChanged<DateTime>? onDateSelected;
  final VoidCallback? onAddEvent;

  const CalendarWorkspaceViewport({
    super.key,
    this.initialDate,
    this.onDateSelected,
    this.onAddEvent,
  });

  @override
  State<CalendarWorkspaceViewport> createState() => _CalendarWorkspaceViewportState();
}

class _CalendarWorkspaceViewportState extends State<CalendarWorkspaceViewport> {
  late DateTime _selectedDate;

  // 📐 State สำหรับสลับโหมดขยายรายละเอียดกิจกรรม (Expanded/Focus Mode)
  bool _isDetailsExpanded = false;

  // 🎨 State โหมด Focus ของส่วนกลาง
  bool _isFocusMode = false;
  int _focusElementCount = 1;
  String? _selectedFocusElementId;

  // 📥 State กำลังลากชิ้นส่วน และสถานะ Hover เหนือโซนถาด
  bool _isDraggingElement = false;
  bool _isDropTargetActive = false;

  // 🪵 State ปฏิทินที่เปิดใช้งานอยู่บนหิ้ง (Shelf Filter)
  Set<String> _activeCalendarTitles = {};

  final GlobalKey<CalendarDiaryFocusViewState> _focusCanvasKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
  }

  void _toggleDetailsExpanded() {
    setState(() {
      _isDetailsExpanded = !_isDetailsExpanded;
    });
  }

  void _setDetailsExpanded(bool expanded) {
    if (_isDetailsExpanded != expanded) {
      setState(() {
        _isDetailsExpanded = expanded;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
      child: Column(
        children: [
          // =============================================================
          // 🪵 1. หิ้งวางปฏิทิน (CalendarShelf) - 🚀 RepaintBoundary
          // =============================================================
          RepaintBoundary(
            child: AnimatedCrossFade(
              firstChild: Column(
                children: [
                  CalendarShelf(
                    onActiveCalendarsChanged: (titles) {
                      if (_activeCalendarTitles.length != titles.length ||
                          !_activeCalendarTitles.containsAll(titles)) {
                        setState(() {
                          _activeCalendarTitles = titles;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                ],
              ),
              secondChild: const SizedBox.shrink(),
              crossFadeState: _isDetailsExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 320),
              sizeCurve: Curves.easeInOutCubic,
            ),
          ),

          // =============================================================
          // 📅 2. ปฏิทินหลัก (MasterCalendar Matrix 7x6 / Focus Canvas) - 🚀 RepaintBoundary
          // =============================================================
          RepaintBoundary(
            child: ClipRect(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: 1.0,
                  end: _isDetailsExpanded ? 0.75 : 1.0,
                ),
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeInOutCubic,
                builder: (context, scaleY, child) {
                  return Align(
                    alignment: Alignment.topCenter,
                    heightFactor: scaleY,
                    child: Transform(
                      transform: Matrix4.diagonal3Values(1.0, scaleY, 1.0),
                      alignment: Alignment.topCenter,
                      child: child,
                    ),
                  );
                },
                child: MasterCalendar(
                  focusCanvasKey: _focusCanvasKey,
                  onDateSelected: (date) {
                    setState(() {
                      _selectedDate = date;
                    });
                    widget.onDateSelected?.call(date);
                  },
                  onFocusModeChanged: (isFocus) {
                    setState(() {
                      _isFocusMode = isFocus;
                      if (!isFocus) {
                        _isDropTargetActive = false;
                      }
                    });
                  },
                  onElementCountChanged: (count) {
                    setState(() {
                      _focusElementCount = count;
                    });
                  },
                  onSelectionChanged: (elementId) {
                    setState(() {
                      _selectedFocusElementId = elementId;
                    });
                  },
                  onDragOverBottomZone: (isOver) {
                    if (_isDropTargetActive != isOver) {
                      setState(() {
                        _isDropTargetActive = isOver;
                      });
                    }
                  },
                  onDraggingChanged: (isDragging) {
                    if (_isDraggingElement != isDragging) {
                      setState(() {
                        _isDraggingElement = isDragging;
                        if (!isDragging) {
                          _isDropTargetActive = false;
                        }
                      });
                    }
                  },
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // =============================================================
          // 📝 3. ส่วนล่าง: ยืดความสูงขึ้น (Expanded Upward) - 🚀 RepaintBoundary
          // =============================================================
          Expanded(
            child: RepaintBoundary(
              child: AnimatedCrossFade(
                crossFadeState: _isFocusMode
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 320),
                firstCurve: Curves.easeOutCubic,
                secondCurve: Curves.easeInCubic,
                sizeCurve: Curves.easeInOutCubic,
                layoutBuilder: (topChild, topChildKey, bottomChild, bottomChildKey) {
                  return Stack(
                    children: [
                      Positioned.fill(
                        key: bottomChildKey,
                        child: bottomChild,
                      ),
                      Positioned.fill(
                        key: topChildKey,
                        child: topChild,
                      ),
                    ],
                  );
                },
                // 📋 1. โหมดปกติ: รายการกิจกรรมประจำวัน (พร้อม Shelf Filter)
                firstChild: CalendarDetailsSection(
                  selectedDate: _selectedDate,
                  isExpanded: _isDetailsExpanded,
                  onToggleExpand: _toggleDetailsExpanded,
                  onExpandChanged: _setDetailsExpanded,
                  onAddEvent: widget.onAddEvent,
                  activeCalendarTitles: _activeCalendarTitles,
                ),
                // 🧰 2. โหมด Focus: ถาดเครื่องมือของส่วนกลาง
                secondChild: FocusToolboxDock(
                  currentElementCount: _focusElementCount,
                  maxQuota: 3,
                  hasSelection: _selectedFocusElementId != null,
                  isDragging: _isDraggingElement,
                  isDropTargetActive: _isDropTargetActive,
                  onAddElement: (element) {
                    if (element.type == FocusElementType.postit && element.color != null) {
                      final bool changed = _focusCanvasKey.currentState?.changeActiveElementColor(element.color!) ?? false;
                      if (changed) return;
                    }
                    final elementWithDate = element.copyWith(date: _selectedDate);
                    _focusCanvasKey.currentState?.addElement(elementWithDate);
                  },
                  onDeleteSelected: () {
                    _focusCanvasKey.currentState?.deleteSelectedElement();
                  },
                  onExitFocus: () {
                    setState(() {
                      _isFocusMode = false;
                      _isDraggingElement = false;
                      _isDropTargetActive = false;
                    });
                  },
                ),
              ),
            ),
          ),

          const SizedBox(height: 6),
        ],
      ),
    );
  }
}
