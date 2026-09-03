import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/widgets/mini_calendar_on_shelf/mini_calendar_on_shelf.dart';
import '../../domain/repositories/calendar_repository.dart';
import '../datasources/local/calendar_local_datasource.dart';
import '../datasources/remote/calendar_remote_datasource.dart';

/// 🚀 Production CalendarRepository (Modular Clean Architecture)
/// ประสานงานระหว่าง Sub-DataSources ย่อยอย่างเป็นระเบียบ:
///   - `local.shelf` & `remote.shelf`: บริหารเล่มปฏิทินบนหิ้ง
///   - `local.events` & `remote.events`: บริหารกิจกรรมรายวัน
///   - `local.outbox` & `remote.sync`: บริหารการส่งงานค้างขึ้น Cloud
class CalendarRepositoryImpl implements CalendarRepository {
  final CalendarLocalDataSource _local;
  final CalendarRemoteDataSource _remote;
  final NetworkInfo _networkInfo;
  static const _uuid = Uuid();

  // 🧠 Memory Cache สำหรับเรนเดอร์ UI ทันที 120fps
  final Map<String, List<CalendarEvent>> _eventsMemoryCache = {};
  List<CalendarShelfItem> _shelfMemoryCache = [];

  CalendarRepositoryImpl({
    CalendarLocalDataSource? localDataSource,
    CalendarRemoteDataSource? remoteDataSource,
    NetworkInfo? networkInfo,
  })  : _local = localDataSource ?? CalendarLocalDataSource(),
        _remote = remoteDataSource ?? CalendarRemoteDataSource(),
        _networkInfo = networkInfo ?? const NetworkInfoImpl();

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  String? get _currentUserId => _remote.currentUserId;

  // ===========================================================================
  // 🔄 BACKGROUND SYNC ENGINE (ระบายคิว Outbox ขึ้น Server)
  // ===========================================================================

  Future<void> _flushPendingSyncQueue() async {
    final uid = _currentUserId;
    if (uid == null) return;

    final hasInternet = await _networkInfo.isConnected;
    if (!hasInternet) {
      debugPrint('📴 [Local Outbox] ไม่มีอินเทอร์เน็ต — พักงานค้างส่งไว้ใน SQLite Queue');
      return;
    }

    try {
      final pendingList = await _local.outbox.getPendingChanges();
      if (pendingList.isEmpty) return;

      debugPrint('🌐 [Remote Sync] พบเน็ตพร้อมใช้งาน — กำลังซิงค์ ${pendingList.length} รายการขึ้น Server');
      for (final change in pendingList) {
        try {
          await _remote.sync.processPendingMutation(change, userId: uid);
          await _local.outbox.removePendingChange(change['id'] as String);
        } catch (e) {
          debugPrint('⚠️ ซิงค์รายการ ${change['id']} ล้มเหลว: $e');
        }
      }
    } catch (e) {
      debugPrint('⚠️ Sync Queue flush error: $e');
    }
  }

  // ===========================================================================
  // 📅 1. Daily Events CRUD (ผ่าน local.events และ remote.events)
  // ===========================================================================

  @override
  Future<List<CalendarEvent>> getEventsForDate(DateTime date) async {
    final key = _dateKey(date);
    final uid = _currentUserId;

    if (uid == null) {
      return _eventsMemoryCache[key] ?? [];
    }

    // 1. [LOCAL FIRST]
    final localEvents = await _local.events.getEventsForDate(date, userId: uid);
    _eventsMemoryCache[key] = localEvents;

    // 2. [SERVER SYNC]
    final hasInternet = await _networkInfo.isConnected;
    if (hasInternet) {
      try {
        final serverEvents = await _remote.events.getEventsForDate(date, userId: uid);
        _eventsMemoryCache[key] = serverEvents;

        for (final ev in serverEvents) {
          await _local.events.insertEvent(ev, userId: uid);
        }
        return serverEvents;
      } catch (e) {
        debugPrint('⚠️ ดึงกิจกรรมจาก Server ไม่สำเร็จ: $e');
      }
    }

    return localEvents;
  }

  @override
  List<CalendarEvent> getEventsForDateSync(DateTime date) {
    final key = _dateKey(date);
    return _eventsMemoryCache[key] ?? [];
  }

  @override
  Future<void> addEvent(CalendarEvent event) async {
    final uid = _currentUserId;
    if (uid == null) return;

    final String eventId = event.id.isNotEmpty ? event.id : _uuid.v4();
    final safeEvent = event.copyWith(id: eventId);
    final key = _dateKey(safeEvent.date);

    // 1. [LOCAL LAYER]
    final currentList = List<CalendarEvent>.from(_eventsMemoryCache[key] ?? []);
    currentList.add(safeEvent);
    _eventsMemoryCache[key] = currentList;

    await _local.events.insertEvent(safeEvent, userId: uid);

    // 2. [SERVER LAYER]
    _flushPendingSyncQueue();
  }

  @override
  Future<void> updateEvent(CalendarEvent event) async {
    final uid = _currentUserId;
    if (uid == null) return;

    final key = _dateKey(event.date);

    // 1. [LOCAL LAYER]
    final currentList = List<CalendarEvent>.from(_eventsMemoryCache[key] ?? []);
    final index = currentList.indexWhere((e) => e.id == event.id);
    if (index != -1) {
      currentList[index] = event;
    } else {
      currentList.add(event);
    }
    _eventsMemoryCache[key] = currentList;

    await _local.events.updateEvent(event, userId: uid);

    // 2. [SERVER LAYER]
    _flushPendingSyncQueue();
  }

  @override
  Future<void> deleteEvent(CalendarEvent event) async {
    final key = _dateKey(event.date);

    // 1. [LOCAL LAYER]
    final currentList = List<CalendarEvent>.from(_eventsMemoryCache[key] ?? []);
    currentList.removeWhere((e) => e.id == event.id);
    _eventsMemoryCache[key] = currentList;

    await _local.events.deleteEvent(event.id);

    // 2. [SERVER LAYER]
    _flushPendingSyncQueue();
  }

  // ===========================================================================
  // 🪵 2. Shelf Calendars CRUD (ผ่าน local.shelf และ remote.shelf)
  // ===========================================================================

  @override
  Future<List<CalendarShelfItem>> getShelfCalendars() async {
    final uid = _currentUserId;
    if (uid == null) {
      return _shelfMemoryCache;
    }

    // 1. [LOCAL FIRST]
    final localCalendars = await _local.shelf.getCalendars(userId: uid);
    _shelfMemoryCache = localCalendars;

    // 2. [SERVER SYNC]
    final hasInternet = await _networkInfo.isConnected;
    if (hasInternet) {
      try {
        final serverCalendars = await _remote.shelf.getCalendars(userId: uid);
        if (serverCalendars.isNotEmpty) {
          _shelfMemoryCache = serverCalendars;
          for (final cal in serverCalendars) {
            await _local.shelf.insertCalendar(cal, userId: uid);
          }
          return serverCalendars;
        }
      } catch (e) {
        debugPrint('⚠️ ดึงปฏิทินจาก Server ไม่สำเร็จ: $e');
      }
    }

    return localCalendars;
  }

  @override
  Future<void> addShelfCalendar(CalendarShelfItem item) async {
    final uid = _currentUserId;
    if (uid == null) return;

    final String calId = item.id ?? _uuid.v4();
    final safeItem = item.copyWith(id: calId);

    // 1. [LOCAL LAYER]
    _shelfMemoryCache = [..._shelfMemoryCache, safeItem];
    await _local.shelf.insertCalendar(safeItem, userId: uid);

    // 2. [SERVER LAYER]
    _flushPendingSyncQueue();
  }

  @override
  Future<void> updateShelfCalendar(int index, CalendarShelfItem item) async {
    final uid = _currentUserId;
    if (uid == null || index < 0 || index >= _shelfMemoryCache.length) return;

    final safeItem = item.id != null ? item : item.copyWith(id: _shelfMemoryCache[index].id);

    // 1. [LOCAL LAYER]
    final updatedList = List<CalendarShelfItem>.from(_shelfMemoryCache);
    updatedList[index] = safeItem;
    _shelfMemoryCache = updatedList;

    await _local.shelf.updateCalendar(safeItem, userId: uid);

    // 2. [SERVER LAYER]
    _flushPendingSyncQueue();
  }

  @override
  Future<void> deleteShelfCalendar(int index) async {
    if (index < 0 || index >= _shelfMemoryCache.length) return;
    final item = _shelfMemoryCache[index];

    // 1. [LOCAL LAYER]
    final updatedList = List<CalendarShelfItem>.from(_shelfMemoryCache);
    updatedList.removeAt(index);
    _shelfMemoryCache = updatedList;

    if (item.id != null) {
      await _local.shelf.deleteCalendar(item.id!);
    }

    // 2. [SERVER LAYER]
    _flushPendingSyncQueue();
  }
}
