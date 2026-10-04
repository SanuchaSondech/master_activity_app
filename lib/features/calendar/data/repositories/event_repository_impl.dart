import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/recurrence_engine.dart';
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
  }) : _local = localDataSource ?? CalendarLocalDataSource(),
       _remote = remoteDataSource ?? CalendarRemoteDataSource(),
       _networkInfo = networkInfo ?? const NetworkInfoImpl(),
       _syncService =
           syncService ??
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
  String get _effectiveUserId => _currentUserId ?? 'local_user';

  void clearAllCache() {
    _eventsMemoryCache.clear();
    _syncedMonths.clear();
  }

  void removeEventsForCalendar(String calendarId) {
    for (final dateKey in _eventsMemoryCache.keys) {
      _eventsMemoryCache[dateKey]?.removeWhere(
        (e) => e.calendarId == calendarId,
      );
    }
  }

  /// คำนวณและแตก Virtual Events จาก Recurring Masters และประกอบเข้ากับ Memory Cache
  void _populateEventsToCache({
    required List<CalendarEvent> localEvents,
    required Map<String, Set<String>> completionsMap,
    required DateTime month,
  }) {
    final prefix = _monthKey(month);
    final rangeStart = DateTime(month.year, month.month, 1);
    final rangeEnd = DateTime(
      month.year,
      month.month + 1,
      1,
    ).subtract(const Duration(milliseconds: 1));

    final Map<String, List<CalendarEvent>> grouped = {};

    for (final event in localEvents) {
      if (!event.isRecurring) {
        // Regular Event (Non-recurring)
        final key = _dateKey(event.date);
        if (key.startsWith(prefix)) {
          grouped.putIfAbsent(key, () => []).add(event);
        }
      } else {
        // Recurring Master Event -> ขยาย Virtual Occurrences ใน RAM
        final rule = event.recurrenceRule!;
        final dates = RecurrenceEngine.generateOccurrences(
          startDate: event.date,
          rule: rule,
          rangeStart: rangeStart,
          rangeEnd: rangeEnd,
        );

        final completedDates = completionsMap[event.id] ?? {};

        for (final occDate in dates) {
          final occKey = _dateKey(occDate);
          final isDone = completedDates.contains(occKey);
          final virtualOcc = RecurrenceEngine.createVirtualOccurrence(
            event,
            occDate,
            isCompleted: isDone,
          );
          grouped.putIfAbsent(occKey, () => []).add(virtualOcc);
        }
      }
    }

    _eventsMemoryCache.removeWhere((k, _) => k.startsWith(prefix));
    _eventsMemoryCache.addAll(grouped);
  }

  /// 🚀 โหลดข้อมูลกิจกรรมทั้งเดือน:
  /// 1. อ่านจาก SQLite ลง Memory Cache ทันที (0-1ms) ทำให้หน้าปฏิทินเรนเดอร์ได้ทันที
  /// 2. หากมีเน็ตและยังไม่เคยซิงค์เดือนนี้ในเซสชันปัจจุบัน จะดึงจาก Server 1 ครั้งใน Background แล้วอัปเดตลงเครื่อง
  @override
  Future<void> loadEventsForMonth(DateTime month) async {
    final uid = _currentUserId;
    if (uid == null) return;

    // 1. [LOCAL FIRST] อ่านจาก SQLite ประจำเครื่องลง Memory Cache ทันที
    final localEvents = await _local.events.getEventsForMonth(
      month,
      userId: uid,
    );
    final completionsMap = await _local.completions.getCompletionsForMonth(
      month,
    );

    _populateEventsToCache(
      localEvents: localEvents,
      completionsMap: completionsMap,
      month: month,
    );

    // 2. [SERVER SYNC] ดึงจาก Supabase Cloud เฉพาะตอนเข้าแอป/เปิดเดือนใหม่ครั้งแรกของเซสชัน
    final mKey = _monthKey(month);
    final hasInternet = await _networkInfo.isConnected;
    if (hasInternet && !_syncedMonths.contains(mKey)) {
      try {
        final serverEvents = await _remote.events.getEventsForMonth(
          month,
          userId: uid,
        );
        await _local.events.syncFromServer(
          serverEvents,
          userId: uid,
          forMonth: month,
        );

        final serverCompletions = await _remote.getCompletionsForMonth(
          month,
          userId: uid,
        );
        await _local.completions.syncFromServer(serverCompletions);

        _syncedMonths.add(mKey);

        // รีเฟรชข้อมูลจาก SQLite เข้า Memory Cache อีกครั้งหลังซิงค์เสร็จ
        final updatedLocal = await _local.events.getEventsForMonth(
          month,
          userId: uid,
        );
        final updatedCompletions = await _local.completions
            .getCompletionsForMonth(month);

        _populateEventsToCache(
          localEvents: updatedLocal,
          completionsMap: updatedCompletions,
          month: month,
        );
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

    // 1. [MEMORY CACHE 0ms]
    if (_eventsMemoryCache.containsKey(key)) {
      return _eventsMemoryCache[key]!;
    }

    // 2. [LOCAL SQLITE FALLBACK]
    await loadEventsForMonth(DateTime(date.year, date.month, 1));
    return _eventsMemoryCache[key] ?? [];
  }

  @override
  List<CalendarEvent> getEventsForDateSync(DateTime date) {
    final key = _dateKey(date);
    return _eventsMemoryCache[key] ?? [];
  }

  @override
  Future<void> addEvent(CalendarEvent event) async {
    final uid = _currentUserId;
    final effectiveUid = _effectiveUserId;

    final String eventId = event.id.isNotEmpty ? event.id : _uuid.v4();
    final safeEvent = event.copyWith(
      id: eventId,
      date: DateTime(event.date.year, event.date.month, event.date.day),
    );

    // ⚡ 1. [RAM/OPTIMISTIC UPDATE 0ms]
    final key = _dateKey(safeEvent.date);
    final currentList = List<CalendarEvent>.from(_eventsMemoryCache[key] ?? []);
    currentList.removeWhere((e) => e.id == safeEvent.id);
    currentList.add(safeEvent);
    _eventsMemoryCache[key] = currentList;

    // 2. [LOCAL LAYER]
    await _local.events.insertEvent(safeEvent, userId: effectiveUid);

    // รีโหลดหรืออัปเดตแคชของเดือนนั้น
    await loadEventsForMonth(
      DateTime(safeEvent.date.year, safeEvent.date.month, 1),
    );

    // 3. [SERVER LAYER]
    if (uid != null) {
      _syncService.flushPendingSyncQueue(userId: uid);
    }
  }

  @override
  Future<void> updateEvent(CalendarEvent event) async {
    final uid = _currentUserId;
    final effectiveUid = _effectiveUserId;

    // ถ้าเป็น Virtual Occurrence ให้อัปเดต master event หรือส่งผ่าน toggleEventCompletion
    final masterId = event.actualMasterId;
    final masterEvent = event.isVirtualOccurrence
        ? event.copyWith(id: masterId, masterEventId: null)
        : event;

    // ⚡ 1. [RAM/OPTIMISTIC UPDATE 0ms]
    final key = _dateKey(event.date);
    final currentList = List<CalendarEvent>.from(_eventsMemoryCache[key] ?? []);
    final idx = currentList.indexWhere(
      (e) => e.id == event.id || (event.isVirtualOccurrence && e.actualMasterId == masterId),
    );
    if (idx != -1) {
      currentList[idx] = event;
      _eventsMemoryCache[key] = currentList;
    } else {
      currentList.add(event);
      _eventsMemoryCache[key] = currentList;
    }
    // ถ้ามีการเปลี่ยนวันที่ ให้ลบออกจากแคชวันเดิม
    for (final dKey in _eventsMemoryCache.keys.toList()) {
      if (dKey != key) {
        _eventsMemoryCache[dKey]?.removeWhere(
          (e) => e.id == event.id || (event.isVirtualOccurrence && e.actualMasterId == masterId),
        );
      }
    }

    // 2. [LOCAL LAYER]
    await _local.events.updateEvent(masterEvent, userId: effectiveUid);

    // รีโหลดแคชของเดือนเพื่อให้ Virtual Events สะท้อนค่าใหม่
    await loadEventsForMonth(DateTime(event.date.year, event.date.month, 1));

    // 3. [SERVER LAYER]
    if (uid != null) {
      _syncService.flushPendingSyncQueue(userId: uid);
    }
  }

  @override
  Future<void> deleteEvent(CalendarEvent event) async {
    final uid = _currentUserId;
    final masterId = event.actualMasterId;

    // 1. ลบจาก SQLite (ON DELETE CASCADE จะลบ completions ด้วย)
    await _local.events.deleteEvent(masterId);

    // 2. ลบออกจาก Memory Cache ทั้งหมดที่มี masterId ตรงกัน
    for (final dateKey in _eventsMemoryCache.keys.toList()) {
      _eventsMemoryCache[dateKey]?.removeWhere(
        (e) => e.id == masterId || e.actualMasterId == masterId,
      );
    }

    // 3. [SERVER LAYER]
    if (uid != null) {
      _syncService.flushPendingSyncQueue(userId: uid);
    }
  }

  /// 🎯 ติ๊กทำกิจกรรมเสร็จรายวัน (รองรับทั้ง Regular Event และ Recurring Virtual Occurrence)
  @override
  Future<void> toggleEventCompletion(
    CalendarEvent event,
    DateTime targetDate,
    bool isCompleted,
  ) async {
    final uid = _currentUserId;
    final effectiveUid = _effectiveUserId;

    final dateStr = _dateKey(targetDate);
    final key = _dateKey(targetDate);
    final masterId = event.actualMasterId;

    // ⚡ 1. [RAM/OPTIMISTIC UPDATE 0ms]
    final currentList = List<CalendarEvent>.from(
      _eventsMemoryCache[key] ?? [],
    );
    final idx = currentList.indexWhere(
      (e) => e.id == event.id || e.actualMasterId == masterId,
    );
    if (idx != -1) {
      currentList[idx] = currentList[idx].copyWith(isCompleted: isCompleted);
      _eventsMemoryCache[key] = currentList;
    }

    if (!event.isRecurring && !event.isVirtualOccurrence) {
      // 1. Regular Event: อัปเดตผ่าน updateEvent
      await _local.events.updateEvent(
        event.copyWith(isCompleted: isCompleted),
        userId: effectiveUid,
      );
      await loadEventsForMonth(DateTime(targetDate.year, targetDate.month, 1));
      if (uid != null) {
        _syncService.flushPendingSyncQueue(userId: uid);
      }
    } else {
      // 2. Recurring / Virtual Event:
      // บันทึกลงตาราง event_completions ผ่าน LocalCompletionDataSource
      await _local.completions.setCompleted(
        eventId: masterId,
        dateStr: dateStr,
        isCompleted: isCompleted,
      );

      if (uid != null) {
        _syncService.flushPendingSyncQueue(userId: uid);
      }
    }
  }
}
