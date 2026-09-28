import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/models/calendar_style.dart';
import '../../../../core/models/focus_canvas_element_model.dart';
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

    // 1. [LOCAL FIRST] อ่านจาก SQLite ประจำเครื่องก่อน
    final localCalendars = await _local.shelf.getCalendars(userId: uid);
    if (localCalendars.isNotEmpty) {
      _shelfMemoryCache = localCalendars;
    }

    // 2. ระบาย Outbox Queue ก่อนเพื่อไม่ให้ข้อมูลเก่าค้าง
    await _flushPendingSyncQueue();

    // 3. [SERVER SYNC] ดึงข้อมูลจาก Supabase Cloud เฉพาะเมื่อมีเน็ต
    final hasInternet = await _networkInfo.isConnected;
    if (hasInternet) {
      try {
        final serverCalendars = await _remote.shelf.getCalendars(userId: uid);
        await _local.shelf.syncFromServer(serverCalendars, userId: uid);
        final reloaded = await _local.shelf.getCalendars(userId: uid);
        _shelfMemoryCache = reloaded;

        // หาก server และ local ว่างเปล่าจริงๆ (เช่น ผู้ใช้ล้างข้อมูลใน Supabase DB จนหมด)
        if (serverCalendars.isEmpty && reloaded.isEmpty) {
          _eventsMemoryCache.clear();
          FocusCanvasRepository.clearAll();
          final defaultItem = CalendarShelfItem(
            id: _uuid.v4(),
            title: 'ปฏิทินทั่วไป 📅',
            style: CalendarStyle.basic1,
            headerColor: const Color(0xFFE07A5F),
          );
          await _local.shelf.insertCalendar(defaultItem, userId: uid);
          _shelfMemoryCache = [defaultItem];
          await _flushPendingSyncQueue();
          return [defaultItem];
        }

        return reloaded;
      } catch (e) {
        debugPrint('⚠️ ดึงปฏิทินจาก Server ไม่สำเร็จ: $e');
      }
    }

    // กรณีไม่มีเน็ตและในเครื่องยังไม่เคยมีปฏิทินเลย (เปิดแอปออฟไลน์ครั้งแรกสุด)
    if (_shelfMemoryCache.isEmpty && localCalendars.isEmpty) {
      final defaultItem = CalendarShelfItem(
        id: _uuid.v4(),
        title: 'ปฏิทินทั่วไป 📅',
        style: CalendarStyle.basic1,
        headerColor: const Color(0xFFE07A5F),
      );
      await _local.shelf.insertCalendar(defaultItem, userId: uid);
      _shelfMemoryCache = [defaultItem];
      return [defaultItem];
    }

    return _shelfMemoryCache.isNotEmpty ? _shelfMemoryCache : localCalendars;
  }

  @override
  Future<void> addShelfCalendar(CalendarShelfItem item) async {
    final uid = _currentUserId;
    if (uid == null) return;

    final String calId = (item.id != null && item.id!.isNotEmpty) ? item.id! : _uuid.v4();
    final safeItem = item.copyWith(
      id: calId,
      orderIndex: item.orderIndex != 0 ? item.orderIndex : _shelfMemoryCache.length,
    );

    // 1. [LOCAL LAYER]
    _shelfMemoryCache = [..._shelfMemoryCache.where((c) => c.id != calId), safeItem];
    await _local.shelf.insertCalendar(safeItem, userId: uid);

    // 2. [SERVER LAYER] ระบายคิวขึ้น Server ทันที
    await _flushPendingSyncQueue();
  }

  @override
  Future<void> updateShelfCalendar(int index, CalendarShelfItem item, {String? calendarId}) async {
    final uid = _currentUserId;
    if (uid == null) return;

    String? targetId = calendarId ?? item.id;
    if (targetId == null && index >= 0 && index < _shelfMemoryCache.length) {
      targetId = _shelfMemoryCache[index].id;
    }

    final safeItem = (targetId != null) ? item.copyWith(id: targetId) : item;

    // 1. [LOCAL LAYER] อัปเดตใน Memory Cache
    final updatedList = List<CalendarShelfItem>.from(_shelfMemoryCache);
    final existingIdx = (targetId != null)
        ? updatedList.indexWhere((c) => c.id == targetId)
        : index;

    if (existingIdx != -1 && existingIdx < updatedList.length) {
      updatedList[existingIdx] = safeItem;
    } else {
      updatedList.add(safeItem);
    }
    _shelfMemoryCache = updatedList;

    await _local.shelf.updateCalendar(safeItem, userId: uid);

    // 2. [SERVER LAYER] ระบายคิวขึ้น Server ทันที
    await _flushPendingSyncQueue();
  }

  @override
  Future<void> deleteShelfCalendar(int index, {String? calendarId}) async {
    final uid = _currentUserId;
    if (uid == null) return;

    String? targetId = calendarId;
    if (targetId == null && index >= 0 && index < _shelfMemoryCache.length) {
      targetId = _shelfMemoryCache[index].id;
    }

    // 1. [LOCAL LAYER] ลบออกจาก Memory Cache ทันที
    final updatedList = List<CalendarShelfItem>.from(_shelfMemoryCache);
    if (targetId != null) {
      updatedList.removeWhere((c) => c.id == targetId);
    } else if (index >= 0 && index < updatedList.length) {
      updatedList.removeAt(index);
    }
    _shelfMemoryCache = updatedList;

    // ล้าง Event ของปฏิทินที่ลบออกจาก Memory Cache
    if (targetId != null) {
      for (final dateKey in _eventsMemoryCache.keys) {
        _eventsMemoryCache[dateKey]?.removeWhere((e) => e.calendarId == targetId);
      }
      await _local.shelf.deleteCalendar(targetId);
    }

    // 2. [SERVER LAYER] ระบายคิวลบขึ้น Server ทันที
    await _flushPendingSyncQueue();
  }

  @override
  Future<void> reorderShelfCalendars(int oldIndex, int newIndex) async {
    final uid = _currentUserId;
    if (uid == null) return;
    if (oldIndex < 0 || oldIndex >= _shelfMemoryCache.length) return;
    if (newIndex < 0 || newIndex >= _shelfMemoryCache.length) return;
    if (oldIndex == newIndex) return;

    final list = List<CalendarShelfItem>.from(_shelfMemoryCache);
    final moved = list.removeAt(oldIndex);
    list.insert(newIndex, moved);

    final updatedList = <CalendarShelfItem>[];
    for (int i = 0; i < list.length; i++) {
      updatedList.add(list[i].copyWith(orderIndex: i));
    }
    _shelfMemoryCache = updatedList;

    await _local.shelf.updateCalendarsOrder(updatedList, userId: uid);
    await _flushPendingSyncQueue();
  }

  // ===========================================================================
  // ✨ 3. Focus Elements CRUD (ผ่าน local.focus และ remote.focus)
  // ===========================================================================

  @override
  Future<List<FocusCanvasElement>> getFocusElements(DateTime date) async {
    final uid = _currentUserId;
    if (uid == null) {
      return FocusCanvasRepository.getElements(date);
    }

    // 1. [LOCAL FIRST]
    final localList = await _local.focus.getElementsByDate(date, userId: uid);
    if (localList.isNotEmpty) {
      FocusCanvasRepository.saveElements(date, localList);
    }

    // 2. [SERVER SYNC]
    final hasInternet = await _networkInfo.isConnected;
    if (hasInternet) {
      try {
        final serverList = await _remote.focus.getElementsByDate(date, userId: uid);
        await _local.focus.syncFromServer(serverList, userId: uid, forDate: date);
        FocusCanvasRepository.saveElements(date, serverList);
        return serverList;
      } catch (e) {
        debugPrint('⚠️ ดึง Focus Elements จาก Server ไม่สำเร็จ: $e');
      }
    }

    return localList.isNotEmpty ? localList : FocusCanvasRepository.getElements(date);
  }

  @override
  Future<void> saveFocusElements(DateTime date, List<FocusCanvasElement> elements) async {
    // 1. In-memory
    FocusCanvasRepository.saveElements(date, elements);

    final uid = _currentUserId;
    if (uid == null) return;

    // 2. [LOCAL LAYER]
    await _local.focus.saveAllElementsForDate(date, elements, userId: uid);

    // 3. [SERVER SYNC] ซิงค์ตรงขึ้น Supabase Cloud ทันทีเมื่อมีเน็ต
    final hasInternet = await _networkInfo.isConnected;
    if (hasInternet) {
      try {
        await _remote.focus.saveAllElementsForDate(date, elements, userId: uid);
        for (final el in elements) {
          await _local.outbox.removePendingChangeByRecordId(el.id);
        }
      } catch (e) {
        debugPrint('⚠️ Remote saveAllElementsForDate error: $e');
        _flushPendingSyncQueue();
      }
    } else {
      _flushPendingSyncQueue();
    }
  }

  @override
  Future<void> deleteFocusElement(String elementId) async {
    final uid = _currentUserId;
    if (uid == null) return;

    // 1. [LOCAL LAYER]
    await _local.focus.deleteElement(elementId);

    // 2. [SERVER LAYER] ซิงค์ตรงขึ้น Supabase Cloud ทันทีเมื่อมีเน็ต
    final hasInternet = await _networkInfo.isConnected;
    if (hasInternet) {
      try {
        await _remote.focus.deleteElement(elementId, userId: uid);
        await _local.outbox.removePendingChangeByRecordId(elementId);
      } catch (e) {
        debugPrint('⚠️ Remote deleteFocusElement error: $e');
        _flushPendingSyncQueue();
      }
    } else {
      _flushPendingSyncQueue();
    }
  }
}
