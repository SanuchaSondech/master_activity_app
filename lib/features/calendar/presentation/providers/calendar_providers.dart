import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../../../core/models/calendar_shelf_item_model.dart';
import '../../data/datasources/local/calendar_local_datasource.dart';
import '../../data/datasources/remote/calendar_remote_datasource.dart';
import '../../data/repositories/calendar_repository_impl.dart';
import '../../domain/repositories/calendar_repository.dart';

/// 🌐 Network Info Provider สำหรับตรวจสถานะอินเทอร์เน็ต
final networkInfoProvider = Provider<NetworkInfo>((ref) {
  return const NetworkInfoImpl();
});

/// 📱 [1. LOCAL LAYER Provider]
final calendarLocalDataSourceProvider = Provider<CalendarLocalDataSource>((ref) {
  return CalendarLocalDataSource();
});

/// ☁️ [2. SERVER LAYER Provider]
final calendarRemoteDataSourceProvider = Provider<CalendarRemoteDataSource>((ref) {
  try {
    final client = ref.watch(supabaseClientProvider);
    return CalendarRemoteDataSource(supabase: client);
  } catch (_) {
    return CalendarRemoteDataSource();
  }
});

/// 🚀 Calendar Repository Provider (ประสานงาน Local First + Server Sync)
final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  final localDs = ref.watch(calendarLocalDataSourceProvider);
  final remoteDs = ref.watch(calendarRemoteDataSourceProvider);
  final networkInfo = ref.watch(networkInfoProvider);

  return CalendarRepositoryImpl(
    localDataSource: localDs,
    remoteDataSource: remoteDs,
    networkInfo: networkInfo,
  );
});

/// 🔄 Background Sync Service Provider
final syncServiceProvider = Provider<SyncService>((ref) {
  final localDs = ref.watch(calendarLocalDataSourceProvider);
  final remoteDs = ref.watch(calendarRemoteDataSourceProvider);
  final networkInfo = ref.watch(networkInfoProvider);
  return SyncService(
    localDataSource: localDs,
    remoteDataSource: remoteDs,
    networkInfo: networkInfo,
  );
});

/// 📅 Event Repository Provider
final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return ref.watch(calendarRepositoryProvider);
});

/// 🪵 Shelf Repository Provider
final shelfRepositoryProvider = Provider<ShelfRepository>((ref) {
  return ref.watch(calendarRepositoryProvider);
});

/// ✨ Focus Repository Provider
final focusRepositoryProvider = Provider<FocusRepository>((ref) {
  return ref.watch(calendarRepositoryProvider);
});


/// Revision counter — increment เพื่อบอกให้ Provider โหลดข้อมูลใหม่
final eventStoreRevisionProvider = StateProvider<int>((ref) => 0);

/// Events ของวันที่ระบุ — rebuild อัตโนมัติเมื่อ revision เปลี่ยน
final calendarEventsProvider =
    FutureProvider.family<List<CalendarEvent>, DateTime>((ref, date) async {
  ref.watch(eventStoreRevisionProvider); // ฟัง revision
  final repo = ref.watch(calendarRepositoryProvider);
  return repo.getEventsForDate(date);
});

/// 🪵 Notifier บริหารจัดการรายการปฏิทินบนหิ้ง (Instant UI 0ms + Background Sync)
class ShelfCalendarsNotifier extends AsyncNotifier<List<CalendarShelfItem>> {
  @override
  Future<List<CalendarShelfItem>> build() async {
    final repo = ref.watch(calendarRepositoryProvider);
    return repo.getShelfCalendars();
  }

  /// ➕ เพิ่มปฏิทินใหม่ — อัปเดต UI ทันที 0ms ไม่ต้องรอเน็ต
  Future<void> addCalendar(CalendarShelfItem item) async {
    final current = state.valueOrNull ?? [];
    final updated = [...current, item];
    state = AsyncData(updated);

    try {
      final repo = ref.read(calendarRepositoryProvider);
      await repo.addShelfCalendar(item);
    } catch (_) {}
  }

  /// ✏️ แก้ไขปฏิทิน — อัปเดตเฉพาะเล่มที่แก้ทันที 0ms ไม่กระพริบ
  Future<void> updateCalendar(int index, CalendarShelfItem item, {String? calendarId}) async {
    final current = state.valueOrNull ?? [];
    final updated = List<CalendarShelfItem>.from(current);
    if (index >= 0 && index < updated.length) {
      updated[index] = item;
    } else if (calendarId != null) {
      final idx = updated.indexWhere((c) => c.id == calendarId);
      if (idx != -1) updated[idx] = item;
    }
    state = AsyncData(updated);

    try {
      final repo = ref.read(calendarRepositoryProvider);
      await repo.updateShelfCalendarByIndex(index, item, calendarId: calendarId);
    } catch (_) {}
  }

  /// 🗑️ ลบปฏิทิน — นำออกจาก UI ทันที 0ms ไม่กระพริบหายทั้งหิ้ง
  Future<void> deleteCalendar(int index, {String? calendarId}) async {
    final current = state.valueOrNull ?? [];
    final updated = List<CalendarShelfItem>.from(current);
    if (index >= 0 && index < updated.length) {
      updated.removeAt(index);
    } else if (calendarId != null) {
      updated.removeWhere((c) => c.id == calendarId);
    }
    state = AsyncData(updated);

    try {
      final repo = ref.read(calendarRepositoryProvider);
      await repo.deleteShelfCalendarByIndex(index, calendarId: calendarId);
    } catch (_) {}
  }

  /// 🔄 สลับลำดับปฏิทิน — สลับบน UI ทันที 0ms
  Future<void> reorderCalendars(int oldIndex, int newIndex) async {
    final current = state.valueOrNull ?? [];
    if (oldIndex < 0 || oldIndex >= current.length) return;
    if (newIndex < 0 || newIndex >= current.length) return;
    if (oldIndex == newIndex) return;

    final updated = List<CalendarShelfItem>.from(current);
    final moved = updated.removeAt(oldIndex);
    updated.insert(newIndex, moved);

    for (int i = 0; i < updated.length; i++) {
      updated[i] = updated[i].copyWith(orderIndex: i);
    }
    state = AsyncData(updated);

    try {
      final repo = ref.read(calendarRepositoryProvider);
      await repo.reorderShelfCalendarsByIndex(oldIndex, newIndex);
    } catch (_) {}
  }

  /// 🔄 รีโหลดจาก Server เมื่อจำเป็น
  Future<void> refresh() async {
    final repo = ref.read(calendarRepositoryProvider);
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
