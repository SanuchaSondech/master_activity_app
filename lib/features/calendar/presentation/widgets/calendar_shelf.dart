import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/calendar_style.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/mini_calendar_on_shelf/mini_calendar_on_shelf.dart';
import '../providers/calendar_providers.dart';
import 'edit_calendar_modal.dart';

/// 🪵 Widget หิ้งปฏิทินประจำฟีเจอร์ Calendar (เชื่อมต่อ Riverpod Architecture)
/// รองรับ:
///   - แตะ (Tap)        : Multi-select เปิด/ปิดปฏิทิน พร้อมแจ้งเตือนตัวกรอง (Filter)
///   - แตะค้าง (Long Press): เปิด Modal แก้ไขชื่อ, สี, ดีไซน์ และปุ่มลบปฏิทิน (Delete) ผ่าน Repository
///   - ปุ่ม [+]          : สร้างปฏิทินเล่มใหม่บนหิ้ง (Create) ผ่าน Repository
class CalendarShelf extends ConsumerStatefulWidget {
  final ValueChanged<Set<String>>? onActiveCalendarsChanged;

  const CalendarShelf({
    super.key,
    this.onActiveCalendarsChanged,
  });

  @override
  ConsumerState<CalendarShelf> createState() => _CalendarShelfState();
}

class _CalendarShelfState extends ConsumerState<CalendarShelf> {
  // 📌 สถานะเก็บว่ากำลังเลือกปฏิทินอันไหนอยู่ (เริ่มต้นเลือกทั้งหมด)
  final Set<int> selectedIndices = {};
  Set<String> _lastNotifiedTitles = {};

  void _notifyActiveCalendars(List<CalendarShelfItem> calendars) {
    final activeTitles = calendars.isEmpty
        ? <String>{}
        : selectedIndices
            .where((i) => i < calendars.length)
            .map((i) => calendars[i].title)
            .toSet();

    if (_lastNotifiedTitles.length != activeTitles.length ||
        !_lastNotifiedTitles.containsAll(activeTitles)) {
      _lastNotifiedTitles = Set.from(activeTitles);
      widget.onActiveCalendarsChanged?.call(activeTitles);
    }
  }

  /// 🔘 จัดการการแตะเปิด/ปิด (Multi-Select)
  void _handleToggle(int index, List<CalendarShelfItem> calendars) {
    setState(() {
      if (selectedIndices.contains(index)) {
        selectedIndices.remove(index);
      } else {
        selectedIndices.add(index);
      }
    });
    _notifyActiveCalendars(calendars);
  }

  /// 🎨 จัดการการแตะค้างเพื่อเปิดหน้าต่างแก้ไขและลบ (Long Press to Edit / Delete)
  void _handleLongPress(int index, List<CalendarShelfItem> calendars) {
    if (index >= 0 && index < calendars.length) {
      final currentItem = calendars[index];
      EditCalendarModal.show(
        context,
        item: currentItem,
        index: index,
        totalCount: calendars.length,
        onReorder: (oldIdx, newIdx) async {
          await ref.read(shelfCalendarsProvider.notifier).reorderCalendars(oldIdx, newIdx);
        },
        onSave: (newTitle, newColor, newStyle) async {
          final updatedItem = currentItem.copyWith(
            title: newTitle,
            headerColor: newColor,
            style: newStyle,
          );
          await ref.read(shelfCalendarsProvider.notifier).updateCalendar(
                index,
                updatedItem,
                calendarId: currentItem.id,
              );
          ref.read(eventStoreRevisionProvider.notifier).state++;
        },
        onDelete: () async {
          final idToDelete = currentItem.id;
          await ref.read(shelfCalendarsProvider.notifier).deleteCalendar(
                index,
                calendarId: idToDelete,
              );
          setState(() {
            selectedIndices.remove(index);
          });
          ref.read(eventStoreRevisionProvider.notifier).state++;
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'ลบปฏิทิน "${currentItem.title}" เรียบร้อย 🗑️',
                  style: const TextStyle(fontFamily: 'Prompt', fontSize: 13),
                ),
                behavior: SnackBarBehavior.floating,
                backgroundColor: AppColors.textPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                duration: const Duration(seconds: 2),
              ),
            );
          }
        },
      );
    }
  }

  /// ➕ จัดการการกดปุ่มสร้างปฏิทินใหม่ (Create Calendar)
  void _handleAddCalendar(List<CalendarShelfItem> calendars) {
    final newIndex = calendars.length;
    const defaultColor = AppColors.primary;
    const defaultStyle = CalendarStyle.basic1;
    final newItem = const CalendarShelfItem(
      style: defaultStyle,
      title: '',
      headerColor: defaultColor,
    );

    EditCalendarModal.show(
      context,
      item: newItem,
      index: newIndex,
      totalCount: calendars.length + 1,
      onSave: (newTitle, newColor, newStyle) async {
        final created = CalendarShelfItem(
          style: newStyle,
          title: newTitle,
          headerColor: newColor,
        );
        await ref.read(shelfCalendarsProvider.notifier).addCalendar(created);
        setState(() {
          selectedIndices.add(calendars.length);
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final shelfAsync = ref.watch(shelfCalendarsProvider);
    final calendars = shelfAsync.valueOrNull;

    // ถ้ายังไม่มีข้อมูลในรอบแรกสุดก่อนโหลดเสร็จ
    if (calendars == null) {
      return shelfAsync.when(
        loading: () => const SizedBox(height: 125),
        error: (err, stack) => const SizedBox(height: 125),
        data: (_) => const SizedBox(height: 125),
      );
    }

    // ซิงค์ selectedIndices ให้สอดคล้องกับจำนวน calendars เสมอ
    if (selectedIndices.isEmpty && calendars.isNotEmpty) {
      for (int i = 0; i < calendars.length; i++) {
        selectedIndices.add(i);
      }
    } else {
      selectedIndices.removeWhere((i) => i >= calendars.length);
    }

    // แจ้งเตือน Parent Viewport (Filter) ให้ทราบการเปลี่ยนแปลงเสมอ
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _notifyActiveCalendars(calendars);
      }
    });

    return CoreCalendarShelf(
      items: calendars,
      selectedIndices: selectedIndices,
      onToggleIndex: (index) => _handleToggle(index, calendars),
      onLongPressIndex: (index) => _handleLongPress(index, calendars),
      onAddCalendar: () => _handleAddCalendar(calendars),
    );
  }
}
