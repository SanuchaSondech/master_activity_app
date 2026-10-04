import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/models/calendar_style.dart';
import 'package:master_activity_app/core/theme/theme.dart';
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
  // 📌 สถานะเก็บ ID ของปฏิทินที่เลือกอยู่ (ป้องกันบั๊ก Index คลาดเคลื่อนเมื่อมีการ Reorder หรือ Delete)
  final Set<String> _selectedIds = {};
  Set<String> _lastNotifiedTitles = {};

  void _notifyActiveCalendars(List<CalendarShelfItem> calendars) {
    final activeTitles = calendars.isEmpty
        ? <String>{}
        : calendars
            .where((c) =>
                _selectedIds.contains(c.id) ||
                _selectedIds.contains(c.title) ||
                _selectedIds.contains(c.id ?? c.title))
            .map((c) => c.title)
            .toSet();

    if (_lastNotifiedTitles.length != activeTitles.length ||
        !_lastNotifiedTitles.containsAll(activeTitles)) {
      _lastNotifiedTitles = Set.from(activeTitles);
      widget.onActiveCalendarsChanged?.call(activeTitles);
      ref.read(activeShelfCalendarTitlesProvider.notifier).setTitles(activeTitles);
    }
  }

  /// 🔘 จัดการการแตะเปิด/ปิด (Multi-Select)
  void _handleToggle(int index, List<CalendarShelfItem> calendars) {
    if (index < 0 || index >= calendars.length) return;
    final itemKey = calendars[index].id ?? calendars[index].title;
    setState(() {
      if (_selectedIds.contains(itemKey)) {
        _selectedIds.remove(itemKey);
      } else {
        _selectedIds.add(itemKey);
      }
    });
    _notifyActiveCalendars(calendars);
  }

  /// 🎨 จัดการการแตะค้างเพื่อเปิดหน้าต่างแก้ไขและลบ (Long Press to Edit / Delete)
  void _handleLongPress(int index, List<CalendarShelfItem> calendars, [Rect? sourceRect]) {
    if (index >= 0 && index < calendars.length) {
      final currentItem = calendars[index];
      EditCalendarModal.show(
        context,
        item: currentItem,
        index: index,
        totalCount: calendars.length,
        sourceRect: sourceRect,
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
            _selectedIds.remove(idToDelete ?? currentItem.title);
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
                backgroundColor: context.colors.textPrimary,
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
  void _handleAddCalendar(List<CalendarShelfItem> calendars, [Rect? sourceRect]) {
    final colors = context.colors;
    if (calendars.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'สร้างปฏิทินครบ 3 เล่มแล้ว (จำกัดสูงสุด 3 เล่มสำหรับแพ็กเกจฟรี) 📅',
            style: TextStyle(fontFamily: 'Prompt', fontSize: 13),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: colors.accent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final newIndex = calendars.length;
    final defaultColor = colors.primary;
    const defaultStyle = CalendarStyle.basic1;
    final newItem = CalendarShelfItem(
      style: defaultStyle,
      title: '',
      headerColor: defaultColor,
    );

    EditCalendarModal.show(
      context,
      item: newItem,
      index: newIndex,
      totalCount: calendars.length + 1,
      sourceRect: sourceRect,
      onSave: (newTitle, newColor, newStyle) async {
        final newId = const Uuid().v4();
        final created = CalendarShelfItem(
          id: newId,
          style: newStyle,
          title: newTitle,
          headerColor: newColor,
        );
        await ref.read(shelfCalendarsProvider.notifier).addCalendar(created);
        setState(() {
          _selectedIds.add(newId);
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 125,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // 🪵 1. คานหิ้งไม้ (Static Shelf Base) - วาดและแคชคงที่ ไม่ต้องรีเรนเดอร์ตอนโหลดข้อมูลปฏิทิน
          const Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ShelfWoodBeam(),
          ),

          // 📅 2. แถวปฏิทิน (Dynamic Calendars Layer) - รีเรนเดอร์เฉพาะเลเยอร์นี้เมื่อข้อมูลปฏิทินโหลดเสร็จหรือเปลี่ยนสถานะ
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Consumer(
              builder: (context, ref, _) {
                final shelfAsync = ref.watch(shelfCalendarsProvider);
                final calendars = shelfAsync.valueOrNull;

                ref.listen<Set<String>>(activeShelfCalendarTitlesProvider, (previous, next) {
                  if (calendars != null && next.isNotEmpty) {
                    bool changed = false;
                    for (final item in calendars) {
                      if (next.contains(item.title) || (item.id != null && next.contains(item.id))) {
                        final key = item.id ?? item.title;
                        if (!_selectedIds.contains(key)) {
                          _selectedIds.add(key);
                          changed = true;
                        }
                      }
                    }
                    if (changed) {
                      setState(() {});
                      _notifyActiveCalendars(calendars);
                    }
                  }
                });

                if (calendars != null) {
                  // ซิงค์ _selectedIds ให้ครอบคลุมปฏิทินเริ่มต้นทั้งหมด
                  if (_selectedIds.isEmpty && calendars.isNotEmpty) {
                    for (final c in calendars) {
                      _selectedIds.add(c.id ?? c.title);
                    }
                  } else {
                    final validKeys = calendars
                        .expand((c) => [if (c.id != null) c.id!, c.title])
                        .toSet();
                    _selectedIds.removeWhere((id) => !validKeys.contains(id));
                  }

                  // แจ้งเตือน Parent Viewport (Filter) เฉพาะเมื่อมีการเปลี่ยนแปลงจริงเท่านั้น (หลีกเลี่ยง PostFrameCallback ทุกเฟรม)
                  final activeTitles = calendars
                      .where((c) =>
                          _selectedIds.contains(c.id) ||
                          _selectedIds.contains(c.title) ||
                          _selectedIds.contains(c.id ?? c.title))
                      .map((c) => c.title)
                      .toSet();

                  final bool titlesChanged = calendars.isEmpty
                      ? _lastNotifiedTitles.isNotEmpty
                      : _lastNotifiedTitles.length != activeTitles.length ||
                          !_lastNotifiedTitles.containsAll(activeTitles);

                  if (titlesChanged) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        _notifyActiveCalendars(calendars);
                      }
                    });
                  }
                }

                final selectedIndices = <int>{};
                if (calendars != null) {
                  for (int i = 0; i < calendars.length; i++) {
                    if (_selectedIds.contains(calendars[i].id) ||
                        _selectedIds.contains(calendars[i].title) ||
                        _selectedIds.contains(calendars[i].id ?? calendars[i].title)) {
                      selectedIndices.add(i);
                    }
                  }
                }

                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    // 📅 แถวปฏิทิน (แสดงเมื่อโหลดข้อมูลเสร็จสิ้น)
                    if (calendars != null)
                      ShelfCalendarRow(
                        items: calendars,
                        selectedIndices: selectedIndices,
                        onToggleIndex: (index) => _handleToggle(index, calendars),
                        onLongPressIndex: (index, [rect]) => _handleLongPress(index, calendars, rect),
                        onAddCalendar: ([rect]) => _handleAddCalendar(calendars, rect),
                      )
                    else
                      const SizedBox(height: 108),

                    // 🐱 น้องแมวตัวยาวนอนบังหิ้งตอนโหลดข้อมูล (เมื่อโหลดเสร็จจะสไลด์ออกทางซ้ายอย่างนุ่มนวล)
                    Positioned(
                      bottom: 24,
                      left: 0,
                      right: 0,
                      child: ShelfSleepingCatCover(
                        isLoading: calendars == null,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}