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

  void _notifyActiveCalendars(List<CalendarShelfItem> calendars) {
    if (calendars.isEmpty) {
      widget.onActiveCalendarsChanged?.call({});
      return;
    }
    final activeTitles = selectedIndices
        .where((i) => i < calendars.length)
        .map((i) => calendars[i].title)
        .toSet();
    widget.onActiveCalendarsChanged?.call(activeTitles);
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
        onSave: (newTitle, newColor, newStyle) async {
          final updatedItem = currentItem.copyWith(
            title: newTitle,
            headerColor: newColor,
            style: newStyle,
          );
          await ref.read(calendarRepositoryProvider).updateShelfCalendar(index, updatedItem);
          ref.read(shelfRevisionProvider.notifier).state++;
        },
        onDelete: () async {
          await ref.read(calendarRepositoryProvider).deleteShelfCalendar(index);
          ref.read(shelfRevisionProvider.notifier).state++;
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
      title: 'ปฏิทินใหม่ 📖',
      headerColor: defaultColor,
    );

    EditCalendarModal.show(
      context,
      item: newItem,
      index: newIndex,
      onSave: (newTitle, newColor, newStyle) async {
        final created = CalendarShelfItem(
          style: newStyle,
          title: newTitle,
          headerColor: newColor,
        );
        await ref.read(calendarRepositoryProvider).addShelfCalendar(created);
        selectedIndices.add(newIndex);
        ref.read(shelfRevisionProvider.notifier).state++;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final shelfAsync = ref.watch(shelfCalendarsProvider);

    return shelfAsync.when(
      loading: () => const SizedBox(height: 125),
      error: (err, stack) => const SizedBox(height: 125),
      data: (calendars) {
        // ซิงค์ selectedIndices ถ้า calendars มีการเปลี่ยนแปลง
        if (selectedIndices.isEmpty && calendars.isNotEmpty) {
          for (int i = 0; i < calendars.length; i++) {
            selectedIndices.add(i);
          }
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _notifyActiveCalendars(calendars);
          });
        } else {
          selectedIndices.removeWhere((i) => i >= calendars.length);
        }

        return CoreCalendarShelf(
          items: calendars,
          selectedIndices: selectedIndices,
          onToggleIndex: (index) => _handleToggle(index, calendars),
          onLongPressIndex: (index) => _handleLongPress(index, calendars),
          onAddCalendar: () => _handleAddCalendar(calendars),
        );
      },
    );
  }
}
