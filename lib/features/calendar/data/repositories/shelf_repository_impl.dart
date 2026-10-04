import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/models/calendar_shelf_item_model.dart';
import '../../../../core/models/calendar_style.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/repositories/shelf_repository.dart';
import '../datasources/local/calendar_local_datasource.dart';
import '../datasources/remote/calendar_remote_datasource.dart';
import '../services/sync_service.dart';

/// 🪵 Concrete Implementation of ShelfRepository
class ShelfRepositoryImpl implements ShelfRepository {
  final CalendarLocalDataSource _local;
  final CalendarRemoteDataSource _remote;
  final NetworkInfo _networkInfo;
  final SyncService _syncService;
  VoidCallback? onDatabaseWipe;
  void Function(String calendarId)? onCalendarDeleted;
  static const _uuid = Uuid();

  List<CalendarShelfItem> _shelfMemoryCache = [];

  ShelfRepositoryImpl({
    CalendarLocalDataSource? localDataSource,
    CalendarRemoteDataSource? remoteDataSource,
    NetworkInfo? networkInfo,
    SyncService? syncService,
    this.onDatabaseWipe,
    this.onCalendarDeleted,
  })  : _local = localDataSource ?? CalendarLocalDataSource(),
        _remote = remoteDataSource ?? CalendarRemoteDataSource(),
        _networkInfo = networkInfo ?? const NetworkInfoImpl(),
        _syncService = syncService ??
            SyncService(
              localDataSource: localDataSource,
              remoteDataSource: remoteDataSource,
              networkInfo: networkInfo,
            );

  // 🛡️ บันทึกว่าซิงค์หิ้งปฏิทินจากเซิร์ฟเวอร์แล้วในเซสชันนี้ (ดึงครั้งเดียวตอนเข้าแอป)
  bool _hasSyncedShelf = false;

  String? get _currentUserId => _remote.currentUserId;

  void clearAllCache() {
    _shelfMemoryCache = [];
    _hasSyncedShelf = false;
  }

  String get _effectiveUserId => _currentUserId ?? 'local_user';

  @override
  Future<List<CalendarShelfItem>> getShelfCalendars() async {
    final uid = _currentUserId;
    final effectiveUid = _effectiveUserId;

    // 1. [LOCAL FIRST] อ่านจาก SQLite ประจำเครื่องก่อน
    final localCalendars = await _local.shelf.getCalendars(userId: effectiveUid);
    if (localCalendars.isNotEmpty) {
      _shelfMemoryCache = localCalendars;
    }

    if (uid == null) {
      if (_shelfMemoryCache.isEmpty && localCalendars.isEmpty) {
        final defaultItem = CalendarShelfItem(
          id: _uuid.v4(),
          title: 'ปฏิทินทั่วไป 📅',
          style: CalendarStyle.basic1,
          headerColor: const Color(0xFFE07A5F),
        );
        await _local.shelf.insertCalendar(defaultItem, userId: effectiveUid);
        _shelfMemoryCache = [defaultItem];
        return [defaultItem];
      }
      return _shelfMemoryCache.isNotEmpty ? _shelfMemoryCache : localCalendars;
    }

    // 2. ระบาย Outbox Queue ก่อนเพื่อไม่ให้ข้อมูลเก่าค้าง
    await _syncService.flushPendingSyncQueue(userId: uid);

    // 3. [SERVER SYNC] ดึงข้อมูลจาก Supabase Cloud เฉพาะตอนเข้าแอปครั้งแรกของเซสชัน
    final hasInternet = await _networkInfo.isConnected;
    if (hasInternet && !_hasSyncedShelf) {
      try {
        final serverCalendars = await _remote.shelf.getCalendars(userId: uid);
        await _local.shelf.syncFromServer(serverCalendars, userId: uid);
        final reloaded = await _local.shelf.getCalendars(userId: uid);
        _shelfMemoryCache = reloaded;
        _hasSyncedShelf = true;

        // หาก server และ local ว่างเปล่าจริงๆ (เช่น ผู้ใช้ล้างข้อมูลใน Supabase DB จนหมด)
        if (serverCalendars.isEmpty && reloaded.isEmpty) {
          onDatabaseWipe?.call();
          final defaultItem = CalendarShelfItem(
            id: _uuid.v4(),
            title: 'ปฏิทินทั่วไป 📅',
            style: CalendarStyle.basic1,
            headerColor: const Color(0xFFE07A5F),
          );
          await _local.shelf.insertCalendar(defaultItem, userId: uid);
          _shelfMemoryCache = [defaultItem];
          await _syncService.flushPendingSyncQueue(userId: uid);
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
      await _local.shelf.insertCalendar(defaultItem, userId: effectiveUid);
      _shelfMemoryCache = [defaultItem];
      return [defaultItem];
    }

    return _shelfMemoryCache.isNotEmpty ? _shelfMemoryCache : localCalendars;
  }

  @override
  Future<void> addShelfCalendar(CalendarShelfItem item) async {
    final uid = _currentUserId;
    final effectiveUid = _effectiveUserId;
    if (_shelfMemoryCache.length >= 3) {
      debugPrint('⚠️ ไม่สามารถสร้างปฏิทินเกิน 3 เล่มในแพ็กเกจฟรี');
      return;
    }

    final String calId = (item.id != null && item.id!.isNotEmpty) ? item.id! : _uuid.v4();
    final safeItem = item.copyWith(
      id: calId,
      orderIndex: item.orderIndex != 0 ? item.orderIndex : _shelfMemoryCache.length,
    );

    // 1. [LOCAL LAYER]
    _shelfMemoryCache = [..._shelfMemoryCache.where((c) => c.id != calId), safeItem];
    await _local.shelf.insertCalendar(safeItem, userId: effectiveUid);

    // 2. [SERVER LAYER] ระบายคิวขึ้น Server ทันที
    if (uid != null) {
      await _syncService.flushPendingSyncQueue(userId: uid);
    }
  }

  @override
  Future<void> updateShelfCalendar(String calendarId, CalendarShelfItem item) async {
    final uid = _currentUserId;
    final effectiveUid = _effectiveUserId;

    final safeItem = item.copyWith(id: calendarId);

    // 1. [LOCAL LAYER] อัปเดตใน Memory Cache
    final updatedList = List<CalendarShelfItem>.from(_shelfMemoryCache);
    final existingIdx = updatedList.indexWhere((c) => c.id == calendarId);

    if (existingIdx != -1) {
      updatedList[existingIdx] = safeItem;
    } else {
      updatedList.add(safeItem);
    }
    _shelfMemoryCache = updatedList;

    await _local.shelf.updateCalendar(safeItem, userId: effectiveUid);

    // 2. [SERVER LAYER] ระบายคิวขึ้น Server ทันที
    if (uid != null) {
      await _syncService.flushPendingSyncQueue(userId: uid);
    }
  }

  @override
  Future<void> deleteShelfCalendar(String calendarId) async {
    final uid = _currentUserId;

    // 1. [LOCAL LAYER] ลบออกจาก Memory Cache ทันที
    final updatedList = List<CalendarShelfItem>.from(_shelfMemoryCache);
    updatedList.removeWhere((c) => c.id == calendarId);
    _shelfMemoryCache = updatedList;

    onCalendarDeleted?.call(calendarId);
    await _local.shelf.deleteCalendar(calendarId);

    // 2. [SERVER LAYER] ระบายคิวลบขึ้น Server ทันที
    if (uid != null) {
      await _syncService.flushPendingSyncQueue(userId: uid);
    }
  }

  @override
  Future<void> reorderShelfCalendars(List<String> orderedCalendarIds) async {
    final uid = _currentUserId;
    final effectiveUid = _effectiveUserId;

    final currentMap = {for (final item in _shelfMemoryCache) if (item.id != null) item.id!: item};
    final updatedList = <CalendarShelfItem>[];

    for (int i = 0; i < orderedCalendarIds.length; i++) {
      final id = orderedCalendarIds[i];
      final item = currentMap[id];
      if (item != null) {
        updatedList.add(item.copyWith(orderIndex: i));
      }
    }

    _shelfMemoryCache = updatedList;
    await _local.shelf.updateCalendarsOrder(updatedList, userId: effectiveUid);
    if (uid != null) {
      await _syncService.flushPendingSyncQueue(userId: uid);
    }
  }
}
