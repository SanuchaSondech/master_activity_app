import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/repositories/event_repository.dart';
import '../datasources/local/calendar_local_datasource.dart';
import '../datasources/remote/calendar_remote_datasource.dart';
import '../services/sync_service.dart';

/// 📅 Concrete Implementation of EventRepository
class EventRepositoryImpl implements EventRepository {
  final CalendarLocalDataSource _local;
  final CalendarRemoteDataSource _remote;
  final NetworkInfo _networkInfo;
  final SyncService _syncService;
  static const _uuid = Uuid();

  // 🧠 Memory Cache สำหรับเรนเดอร์ UI ทันที 120fps
  final Map<String, List<CalendarEvent>> _eventsMemoryCache = {};

  EventRepositoryImpl({
    CalendarLocalDataSource? localDataSource,
    CalendarRemoteDataSource? remoteDataSource,
    NetworkInfo? networkInfo,
    SyncService? syncService,
  })  : _local = localDataSource ?? CalendarLocalDataSource(),
        _remote = remoteDataSource ?? CalendarRemoteDataSource(),
        _networkInfo = networkInfo ?? const NetworkInfoImpl(),
        _syncService = syncService ??
            SyncService(
              localDataSource: localDataSource,
              remoteDataSource: remoteDataSource,
              networkInfo: networkInfo,
            );

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  String _monthKey(DateTime month) =>
      '${month.year.toString().padLeft(4, '0')}-${month.month.toString().padLeft(2, '0')}';

  // 🛡️ บันทึกเดือนที่ซิงค์จากเซิร์ฟเวอร์เรียบร้อยแล้วในเซสชันนี้ (ดึงเดือนละครั้ง ไม่ยิงซ้ำ)
  final Set<String> _syncedMonths = {};

  String? get _currentUserId => _remote.currentUserId;

  void clearAllCache() {
    _eventsMemoryCache.clear();
    _syncedMonths.clear();
  }

  void removeEventsForCalendar(String calendarId) {
    for (final dateKey in _eventsMemoryCache.keys) {
      _eventsMemoryCache[dateKey]?.removeWhere((e) => e.calendarId == calendarId);
    }
  }

  /// 🚀 โหลดข้อมูลกิจกรรมทั้งเดือน:
  /// 1. อ่านจาก SQLite ลง Memory Cache ทันที (0-1ms) ทำให้หน้าปฏิทินเรนเดอร์ได้ทันที
  /// 2. หากมีเน็ตและยังไม่เคยซิงค์เดือนนี้ในเซสชันปัจจุบัน จะดึงจาก Server 1 ครั้งใน Background แล้วอัปเดตลงเครื่อง
  @override
  Future<void> loadEventsForMonth(DateTime month) async {
    final uid = _currentUserId;
    if (uid == null) return;

    final prefix = _monthKey(month);

    // 1. [LOCAL FIRST] อ่านจาก SQLite ประจำเครื่องลง Memory Cache ทันที
    final localEvents = await _local.events.getEventsForMonth(month, userId: uid);
    final Map<String, List<CalendarEvent>> grouped = {};
    for (final event in localEvents) {
      final key = _dateKey(event.date);
      grouped.putIfAbsent(key, () => []).add(event);
    }
    _eventsMemoryCache.removeWhere((k, _) => k.startsWith(prefix));
    _eventsMemoryCache.addAll(grouped);

    // 2. [SERVER SYNC] ดึงจาก Supabase Cloud เฉพาะตอนเข้าแอป/เปิดเดือนใหม่ครั้งแรกของเซสชัน
    final mKey = _monthKey(month);
    final hasInternet = await _networkInfo.isConnected;
    if (hasInternet && !_syncedMonths.contains(mKey)) {
      try {
        final serverEvents = await _remote.events.getEventsForMonth(month, userId: uid);
        await _local.events.syncFromServer(serverEvents, userId: uid, forMonth: month);
        _syncedMonths.add(mKey);

        // รีเฟรชข้อมูลจาก SQLite เข้า Memory Cache อีกครั้งหลังซิงค์เสร็จ
        final updatedLocal = await _local.events.getEventsForMonth(month, userId: uid);
        final Map<String, List<CalendarEvent>> updatedGrouped = {};
        for (final event in updatedLocal) {
          final key = _dateKey(event.date);
          updatedGrouped.putIfAbsent(key, () => []).add(event);
        }
        _eventsMemoryCache.removeWhere((k, _) => k.startsWith(prefix));
        _eventsMemoryCache.addAll(updatedGrouped);
      } catch (e) {
        debugPrint('⚠️ ดึงกิจกรรมทั้งเดือนจาก Server ไม่สำเร็จ: $e');
      }
    }
  }

  /// ⚡ ดึงกิจกรรมเฉพาะวัน:
  /// ทำงานแบบ Offline-First 100% จาก Memory / Local SQLite (0ms ไม่มี Loading Shimmer/Spinner และไม่ยิง Server ซ้ำซ้อน)
  @override
  Future<List<CalendarEvent>> getEventsForDate(DateTime date) async {
    final key = _dateKey(date);
    final uid = _currentUserId;

    if (uid == null) {
      return _eventsMemoryCache[key] ?? [];
    }

    // 1. [MEMORY CACHE 0ms]
    if (_eventsMemoryCache.containsKey(key)) {
      return _eventsMemoryCache[key]!;
    }

    // 2. [LOCAL SQLITE FALLBACK]
    final localEvents = await _local.events.getEventsForDate(date, userId: uid);
    _eventsMemoryCache[key] = localEvents;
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
    _syncService.flushPendingSyncQueue(userId: uid);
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
    _syncService.flushPendingSyncQueue(userId: uid);
  }

  @override
  Future<void> deleteEvent(CalendarEvent event) async {
    final uid = _currentUserId;
    if (uid == null) return;

    final key = _dateKey(event.date);

    // 1. [LOCAL LAYER]
    final currentList = List<CalendarEvent>.from(_eventsMemoryCache[key] ?? []);
    currentList.removeWhere((e) => e.id == event.id);
    _eventsMemoryCache[key] = currentList;

    await _local.events.deleteEvent(event.id);

    // 2. [SERVER LAYER]
    _syncService.flushPendingSyncQueue(userId: uid);
  }
}
