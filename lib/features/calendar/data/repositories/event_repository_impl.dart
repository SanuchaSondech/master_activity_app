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

  String? get _currentUserId => _remote.currentUserId;

  void clearAllCache() {
    _eventsMemoryCache.clear();
  }

  void removeEventsForCalendar(String calendarId) {
    for (final dateKey in _eventsMemoryCache.keys) {
      _eventsMemoryCache[dateKey]?.removeWhere((e) => e.calendarId == calendarId);
    }
  }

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
        await _local.events.syncFromServer(serverEvents, userId: uid, forDate: date);
        final reloaded = await _local.events.getEventsForDate(date, userId: uid);
        _eventsMemoryCache[key] = reloaded;
        return reloaded;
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
