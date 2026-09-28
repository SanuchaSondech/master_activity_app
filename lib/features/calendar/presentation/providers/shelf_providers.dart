import 'dart:developer' as developer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    final previousState = state.valueOrNull ?? [];
    final updated = [...previousState, item];
    state = AsyncData(updated);

    try {
      final repo = ref.read(shelfRepositoryProvider);
      await repo.addShelfCalendar(item);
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
    if (index >= 0 && index < updated.length) {
      updated[index] = item;
    } else if (calendarId != null) {
      final idx = updated.indexWhere((c) => c.id == calendarId);
      if (idx != -1) updated[idx] = item;
    }
    state = AsyncData(updated);

    try {
      final repo = ref.read(shelfRepositoryProvider);
      final list = await repo.getShelfCalendars();
      final targetId = calendarId ?? (index >= 0 && index < list.length ? list[index].id : item.id);
      if (targetId != null) {
        await repo.updateShelfCalendar(targetId, item);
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

  /// 🗑️ ลบปฏิทิน — นำออกจาก UI ทันที 0ms ไม่กระพริบหายทั้งหิ้ง พร้อม Rollback หากเกิดข้อผิดพลาด
  Future<void> deleteCalendar(int index, {String? calendarId}) async {
    final previousState = state.valueOrNull ?? [];
    final updated = List<CalendarShelfItem>.from(previousState);
    if (index >= 0 && index < updated.length) {
      updated.removeAt(index);
    } else if (calendarId != null) {
      updated.removeWhere((c) => c.id == calendarId);
    }
    state = AsyncData(updated);

    try {
      final repo = ref.read(shelfRepositoryProvider);
      final list = await repo.getShelfCalendars();
      final targetId = calendarId ?? (index >= 0 && index < list.length ? list[index].id : null);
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

/// Shelf Revision counter (คงไว้เพื่อ backward compatibility ถ้ามีที่อื่น watch)
final shelfRevisionProvider = StateProvider<int>((ref) => 0);
