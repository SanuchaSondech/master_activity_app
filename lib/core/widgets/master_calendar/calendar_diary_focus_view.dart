import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/focus_canvas_element_model.dart';
import '../../utils/calendar_matrix_helper.dart';
import 'focus_canvas/focus_canvas_dot_grid.dart';
import 'focus_canvas/focus_canvas_element_item.dart';
import 'focus_canvas/focus_canvas_empty_state.dart';

/// 📌 Component กระดานผืนผ้าใบ Focus Canvas (แสดงโพสต์อิท, หมุด, และสติ๊กเกอร์)
/// สถาปัตยกรรมแบบแยกส่วน (Modular Composition):
///   - [FocusCanvasDotGridPainter] : ลายจุด Bullet Journal
///   - [FocusCanvasEmptyState]     : หน้าต้อนรับเมื่อกระดานว่าง
///   - [FocusCanvasElementItem]    : ชิ้นส่วน Post-it (พร้อม Text Editor), Pin, Sticker
class CalendarDiaryFocusView extends StatefulWidget {
  final DateTime date;
  final double? height;
  final VoidCallback onClose;
  final ValueChanged<int>? onElementCountChanged;
  final ValueChanged<String?>? onSelectionChanged;
  final ValueChanged<bool>? onDragOverBottomZone;
  final ValueChanged<bool>? onDraggingChanged;
  final Future<List<FocusCanvasElement>> Function(DateTime date)? onLoadFocusElements;
  final void Function(DateTime date, List<FocusCanvasElement> elements)? onSaveFocusElements;
  final void Function(String elementId)? onDeleteFocusElement;

  const CalendarDiaryFocusView({
    super.key,
    required this.date,
    this.height,
    required this.onClose,
    this.onElementCountChanged,
    this.onSelectionChanged,
    this.onDragOverBottomZone,
    this.onDraggingChanged,
    this.onLoadFocusElements,
    this.onSaveFocusElements,
    this.onDeleteFocusElement,
  });

  @override
  State<CalendarDiaryFocusView> createState() => CalendarDiaryFocusViewState();
}

class CalendarDiaryFocusViewState extends State<CalendarDiaryFocusView> {
  List<FocusCanvasElement> _elements = [];
  String? _selectedElementId;
  String? _draggingElementId;
  String? _editingElementId;

  late TextEditingController _textController;
  late FocusNode _focusNode;

  Offset _dragStartFingerPosition = Offset.zero;
  Offset _dragStartElementCenter = Offset.zero;
  bool _isHoveringDropZone = false;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _focusNode = FocusNode();
    _loadElements();
  }

  @override
  void didUpdateWidget(covariant CalendarDiaryFocusView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.date.year != widget.date.year ||
        oldWidget.date.month != widget.date.month ||
        oldWidget.date.day != widget.date.day) {
      _loadElements();
    }
  }

  @override
  void dispose() {
    _persistElements();
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _persistElements() {
    FocusCanvasRepository.saveElements(widget.date, _elements);
    widget.onSaveFocusElements?.call(widget.date, _elements);
  }

  Future<void> _loadElements() async {
    _elements = List.from(FocusCanvasRepository.getElements(widget.date));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onElementCountChanged?.call(_elements.length);
      }
    });

    if (widget.onLoadFocusElements != null) {
      try {
        final loaded = await widget.onLoadFocusElements!(widget.date);
        if (mounted) {
          setState(() {
            _elements = List.from(loaded);
          });
          widget.onElementCountChanged?.call(_elements.length);
        }
      } catch (e) {
        debugPrint('⚠️ Load focus elements error: $e');
      }
    }
  }

  /// ➕ เพิ่มชิ้นส่วนใหม่
  void addElement(FocusCanvasElement element) {
    if (_elements.length >= 4) return;

    setState(() {
      _elements.add(element);
      _selectedElementId = element.id;
      if (element.type == FocusElementType.postit) {
        _editingElementId = element.id;
        _textController.text = element.content ?? '';
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _focusNode.requestFocus();
        });
      }
    });

    _persistElements();
    widget.onElementCountChanged?.call(_elements.length);
    widget.onSelectionChanged?.call(element.id);
    HapticFeedback.lightImpact();
  }

  /// 🗑️ ลบชิ้นส่วนที่เลือก
  void deleteSelectedElement() {
    if (_selectedElementId == null) return;

    final removedId = _selectedElementId;
    setState(() {
      _elements.removeWhere((e) => e.id == removedId);
      _selectedElementId = null;
      _editingElementId = null;
    });

    if (removedId != null) {
      widget.onDeleteFocusElement?.call(removedId);
    }
    _persistElements();
    widget.onElementCountChanged?.call(_elements.length);
    widget.onSelectionChanged?.call(null);
    HapticFeedback.mediumImpact();
  }

  /// 🎨 เปลี่ยนสีชิ้นส่วนที่เลือกทันที
  bool changeActiveElementColor(Color newColor) {
    if (_selectedElementId == null) return false;
    final index = _elements.indexWhere((e) => e.id == _selectedElementId);
    if (index == -1) return false;

    if (_elements[index].type == FocusElementType.postit) {
      setState(() {
        _elements[index] = _elements[index].copyWith(color: newColor);
      });
      _persistElements();
      HapticFeedback.lightImpact();
      return true;
    }
    return false;
  }

  void _finishEditing() {
    if (_editingElementId != null) {
      setState(() {
        _editingElementId = null;
      });
      _focusNode.unfocus();
      _persistElements();
    }
  }

  /// 🔝 นำชิ้นส่วนที่เลือกขึ้นมาอยู่เลเยอร์บนสุด (Z-Index Top)
  void _bringToFront(String elementId) {
    final index = _elements.indexWhere((e) => e.id == elementId);
    if (index != -1 && index != _elements.length - 1) {
      final item = _elements.removeAt(index);
      _elements.add(item);
      _persistElements();
    }
  }

  void _handleDragStart(String elementId, LongPressStartDetails details) {
    _finishEditing();
    HapticFeedback.mediumImpact();
    final index = _elements.indexWhere((e) => e.id == elementId);
    if (index == -1) return;
    final element = _elements[index];

    setState(() {
      _bringToFront(elementId);
      _selectedElementId = elementId;
      _draggingElementId = elementId;
      _dragStartFingerPosition = details.globalPosition;
      _dragStartElementCenter = Offset(element.centerX, element.centerY);
    });
    widget.onSelectionChanged?.call(elementId);
    widget.onDraggingChanged?.call(true);
  }

  void _handleDragUpdate(LongPressMoveUpdateDetails details) {
    if (_draggingElementId == null) return;
    final index = _elements.indexWhere((e) => e.id == _draggingElementId);
    if (index == -1) return;

    final delta = details.globalPosition - _dragStartFingerPosition;
    final newCenter = _dragStartElementCenter + delta;

    final RenderBox? box = context.findRenderObject() as RenderBox?;
    if (box != null) {
      final double globalBottomY = box.localToGlobal(Offset(0, box.size.height)).dy;
      final bool isOverBottom = details.globalPosition.dy > (globalBottomY - 15);

      if (_isHoveringDropZone != isOverBottom) {
        _isHoveringDropZone = isOverBottom;
        widget.onDragOverBottomZone?.call(isOverBottom);
        if (isOverBottom) HapticFeedback.selectionClick();
      }
    }

    setState(() {
      _elements[index] = _elements[index].copyWith(
        centerX: newCenter.dx,
        centerY: newCenter.dy,
      );
    });
  }

  void _handleDragEnd() {
    if (_draggingElementId != null) {
      widget.onDraggingChanged?.call(false);
      if (_isHoveringDropZone) {
        final removedId = _draggingElementId;
        setState(() {
          _elements.removeWhere((e) => e.id == removedId);
          _selectedElementId = null;
          _draggingElementId = null;
          _isHoveringDropZone = false;
        });

        if (removedId != null) {
          widget.onDeleteFocusElement?.call(removedId);
        }
        _persistElements();
        widget.onElementCountChanged?.call(_elements.length);
        widget.onSelectionChanged?.call(null);
        widget.onDragOverBottomZone?.call(false);
        HapticFeedback.heavyImpact();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('เก็บชิ้นส่วนคืนถาดเรียบร้อย', style: TextStyle(fontFamily: 'Prompt', fontSize: 12)),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Color(0xFF3D405B),
            duration: Duration(milliseconds: 1400),
          ),
        );
        return;
      }

      setState(() {
        _draggingElementId = null;
        _isHoveringDropZone = false;
      });
      _persistElements();
      widget.onDragOverBottomZone?.call(false);
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final String thaiMonth = CalendarMatrixHelper.thaiMonths[widget.date.month - 1];
    final int thaiYear = widget.date.year + 543;
    final String formattedDate = '${widget.date.day} $thaiMonth $thaiYear';

    return GestureDetector(
      onTap: () {
        _finishEditing();
        setState(() => _selectedElementId = null);
        widget.onSelectionChanged?.call(null);
      },
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: widget.height ?? 330,
        child: Column(
          children: [
            // 🪵 1. Header Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          _persistElements();
                          widget.onClose();
                        },
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
                        color: const Color(0xFF3D405B),
                        visualDensity: VisualDensity.compact,
                        tooltip: 'กลับไปหน้าปฏิทิน',
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'กระดานโฟกัส ($formattedDate)',
                        style: const TextStyle(
                          fontFamily: 'Prompt',
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3D405B),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () {
                      _persistElements();
                      widget.onClose();
                    },
                    icon: const Icon(Icons.calendar_month_rounded, size: 22),
                    color: const Color(0xFFE07A5F),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'กลับไปหน้าปฏิทิน',
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: Color(0xFFF0ECE3)),

            // 🎨 2. Canvas Area
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // 📐 ลายจุด Bullet Journal (GPU Layer Cache - ไม่ถูก Re-render ขณะลากชิ้นส่วน)
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: const FocusCanvasDotGridPainter(),
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFFBF8F2).withValues(alpha: 0.5),
                              ),
                              alignment: Alignment.bottomCenter,
                              padding: const EdgeInsets.only(bottom: 6),
                              child: const Text(
                                'ลากวางอิสระ • ลากลงด้านล่างเพื่อเก็บคืนถาดเครื่องมือ',
                                style: TextStyle(
                                  fontFamily: 'Prompt',
                                  fontSize: 9.5,
                                  color: Color(0xFFA09B93),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // 🌿 Empty Canvas State
                      if (_elements.isEmpty)
                        const Positioned.fill(
                          child: FocusCanvasEmptyState(),
                        ),

                      // 🧩 Render Elements (GPU Isolated Elements)
                      for (final element in _elements)
                        Positioned(
                          key: ValueKey('pos_${element.id}'),
                          left: element.centerX - (element.width / 2),
                          top: element.centerY - (element.height / 2),
                          child: RepaintBoundary(
                            child: FocusCanvasElementItem(
                              key: ValueKey('item_${element.id}'),
                            element: element,
                            isSelected: _selectedElementId == element.id,
                            isDragging: _draggingElementId == element.id,
                            isEditing: _editingElementId == element.id,
                            textController: _textController,
                            focusNode: _focusNode,
                            onTap: () {
                              setState(() {
                                _selectedElementId = element.id;
                                if (element.type == FocusElementType.postit) {
                                  _editingElementId = element.id;
                                  _textController.text = element.content ?? '';
                                  _focusNode.requestFocus();
                                }
                              });
                              widget.onSelectionChanged?.call(element.id);
                            },
                            onLongPressStart: (details) => _handleDragStart(element.id, details),
                            onLongPressMoveUpdate: (details) => _handleDragUpdate(details),
                            onLongPressEnd: () => _handleDragEnd(),
                            onTextChanged: (text) {
                              final index = _elements.indexWhere((e) => e.id == element.id);
                              if (index != -1) {
                                _elements[index] = element.copyWith(content: text);
                                _persistElements();
                              }
                            },
                            onTapOutsideText: () => _finishEditing(),
                            onResizeWidth: (newWidth) {
                              final index = _elements.indexWhere((e) => e.id == element.id);
                              if (index != -1) {
                                setState(() {
                                  _elements[index] = element.copyWith(width: newWidth);
                                });
                              }
                            },
                            onResizeEnd: () {
                              _persistElements();
                            },
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
