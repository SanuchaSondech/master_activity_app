import 'dart:developer' as developer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/models/calendar_shelf_item_model.dart';
import '../../domain/repositories/calendar_repository.dart';
import '../../domain/repositories/shelf_repository.dart';
import 'sync_providers.dart';

/// 🪵 Shelf Repository Provider
final shelfRepositoryProvider = Provider<ShelfRepository>((ref) {
  return ref.watch(calendarRepositoryProvider);
});

/// 🪵 Notifier บริหารจัดการรายการปฏิทินบนหิ้ง (Instant UI 0ms + Background Sync + Optimistic Rollback)
class ShelfCalendarsNotifier extends AsyncNotifier<List<CalendarShelfItem>> {
  @override
  Future<List<CalendarShelfItem>> build() async {
    final repo = ref.watch(shelfRepositoryProvider);
    return repo.getShelfCalendars();
  }

  /// ➕ เพิ่มปฏิทินใหม่ — อัปเดต UI ทันที 0ms ไม่ต้องรอเน็ต พร้อม Rollback หากเกิดข้อผิดพลาด
  Future<void> addCalendar(CalendarShelfItem item) async {
    final safeItem = (item.id != null && item.id!.isNotEmpty)
        ? item
        : item.copyWith(id: const Uuid().v4());
    final previousState = state.valueOrNull ?? [];
    final updated = [...previousState, safeItem];
    state = AsyncData(updated);

    try {
      final repo = ref.read(shelfRepositoryProvider);
      await repo.addShelfCalendar(safeItem);
    } catch (e, st) {
      developer.log(
        'Failed to add shelf calendar, rolling back optimistic update',
        name: 'ShelfCalendarsNotifier',
        error: e,
        stackTrace: st,
      );
      state = AsyncData(previousState);
      rethrow;
    }
  }

  /// ✏️ แก้ไขปฏิทิน — อัปเดตเฉพาะเล่มที่แก้ทันที 0ms ไม่กระพริบ พร้อม Rollback หากเกิดข้อผิดพลาด
  Future<void> updateCalendar(int index, CalendarShelfItem item, {String? calendarId}) async {
    final previousState = state.valueOrNull ?? [];
    final updated = List<CalendarShelfItem>.from(previousState);
    final targetId = calendarId ?? item.id;
    int targetIdx = -1;

    // 🛡️ ป้องกันบั๊กสลับลำดับแล้วกดยืนยัน: ต้องค้นหาจาก ID เป็นหลักเสมอ เพราะตำแหน่ง index อาจเปลี่ยนไปแล้วจากการ reorder
    if (targetId != null) {
      targetIdx = updated.indexWhere((c) => c.id == targetId);
    }
    if (targetIdx == -1 && index >= 0 && index < updated.length) {
      targetIdx = index;
    }

    if (targetIdx != -1) {
      final existingItem = updated[targetIdx];
      final safeItem = item.copyWith(
        id: item.id ?? existingItem.id,
        orderIndex: existingItem.orderIndex,
      );
      updated[targetIdx] = safeItem;
      state = AsyncData(updated);

      try {
        final repo = ref.read(shelfRepositoryProvider);
        final finalTargetId = targetId ?? safeItem.id;
        if (finalTargetId != null) {
          await repo.updateShelfCalendar(finalTargetId, safeItem);
        }
      } catch (e, st) {
        developer.log(
          'Failed to update shelf calendar, rolling back optimistic update',
          name: 'ShelfCalendarsNotifier',
          error: e,
          stackTrace: st,
        );
        state = AsyncData(previousState);
        rethrow;
      }
    }
  }

  /// 🗑️ ลบปฏิทิน — นำออกจาก UI ทันที 0ms ไม่กระพริบหายทั้งหิ้ง พร้อม Rollback หากเกิดข้อผิดพลาด
  Future<void> deleteCalendar(int index, {String? calendarId}) async {
    final previousState = state.valueOrNull ?? [];
    final updated = List<CalendarShelfItem>.from(previousState);
    final targetId = calendarId ?? (index >= 0 && index < previousState.length ? previousState[index].id : null);
    final targetItem = targetId != null
        ? previousState.where((c) => c.id == targetId).firstOrNull
        : (index >= 0 && index < previousState.length ? previousState[index] : null);

    if (targetId != null) {
      updated.removeWhere((c) => c.id == targetId);
    } else if (index >= 0 && index < updated.length) {
      updated.removeAt(index);
    }
    state = AsyncData(updated);

    if (targetItem != null) {
      ref.read(activeShelfCalendarTitlesProvider.notifier).removeTitle(targetItem.title);
      if (targetItem.id != null) {
        ref.read(activeShelfCalendarTitlesProvider.notifier).removeTitle(targetItem.id!);
      }
    }

    try {
      final repo = ref.read(shelfRepositoryProvider);
      if (targetId != null) {
        await repo.deleteShelfCalendar(targetId);
      }
    } catch (e, st) {
      developer.log(
        'Failed to delete shelf calendar, rolling back optimistic update',
        name: 'ShelfCalendarsNotifier',
        error: e,
        stackTrace: st,
      );
      state = AsyncData(previousState);
      rethrow;
    }
  }

  /// 🔄 สลับลำดับปฏิทิน — สลับบน UI ทันที 0ms พร้อม Rollback หากเกิดข้อผิดพลาด
  Future<void> reorderCalendars(int oldIndex, int newIndex) async {
    final previousState = state.valueOrNull ?? [];
    if (oldIndex < 0 || oldIndex >= previousState.length) return;
    if (newIndex < 0 || newIndex >= previousState.length) return;
    if (oldIndex == newIndex) return;

    final updated = List<CalendarShelfItem>.from(previousState);
    final moved = updated.removeAt(oldIndex);
    updated.insert(newIndex, moved);

    for (int i = 0; i < updated.length; i++) {
      updated[i] = updated[i].copyWith(orderIndex: i);
    }
    state = AsyncData(updated);

    try {
      final repo = ref.read(shelfRepositoryProvider);
      final ids = updated.map((c) => c.id ?? '').where((id) => id.isNotEmpty).toList();
      await repo.reorderShelfCalendars(ids);
    } catch (e, st) {
      developer.log(
        'Failed to reorder shelf calendars, rolling back optimistic update',
        name: 'ShelfCalendarsNotifier',
        error: e,
        stackTrace: st,
      );
      state = AsyncData(previousState);
      rethrow;
    }
  }

  /// 🔄 รีโหลดจาก Server เมื่อจำเป็น
  Future<void> refresh() async {
    final repo = ref.read(shelfRepositoryProvider);
    final refreshed = await repo.getShelfCalendars();
    state = AsyncData(refreshed);
  }
}

/// Shelf Calendars Provider (AsyncNotifierProvider สำหรับ Instant UI 0ms)
final shelfCalendarsProvider =
    AsyncNotifierProvider<ShelfCalendarsNotifier, List<CalendarShelfItem>>(
  ShelfCalendarsNotifier.new,
);

/// 🪵 StateNotifier ควบคุมเล่มปฏิทินที่กำลังเปิดใช้งานอยู่บนหิ้ง (Active Shelf Calendars)
class ActiveShelfCalendarTitlesNotifier extends StateNotifier<Set<String>> {
  final Ref _ref;

  ActiveShelfCalendarTitlesNotifier(this._ref) : super({});

  void setTitles(Set<String> titles) {
    if (state.length != titles.length || !state.containsAll(titles)) {
      state = Set.from(titles);
    }
  }

  void activateCalendar(String titleOrId) {
    if (titleOrId.isEmpty) return;
    final shelfItems = _ref.read(shelfCalendarsProvider).valueOrNull ?? [];
    String? matchedTitle;
    for (final item in shelfItems) {
      if (item.id == titleOrId || item.title == titleOrId) {
        matchedTitle = item.title;
        break;
      }
    }
    final target = matchedTitle ?? titleOrId;
    if (!state.contains(target)) {
      state = {...state, target};
    }
  }

  void removeTitle(String titleOrId) {
    final updated = Set<String>.from(state)..remove(titleOrId);
    state = updated;
  }
}

/// Active Shelf Calendar Titles Provider
final activeShelfCalendarTitlesProvider =
    StateNotifierProvider<ActiveShelfCalendarTitlesNotifier, Set<String>>((ref) {
  return ActiveShelfCalendarTitlesNotifier(ref);
});

/// Shelf Revision counter (คงไว้เพื่อ backward compatibility ถ้ามีที่อื่น watch)
final shelfRevisionProvider = StateProvider<int>((ref) => 0);
