import 'package:flutter/foundation.dart';
import '../../../../core/models/focus_canvas_element_model.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/repositories/focus_repository.dart';
import '../datasources/local/calendar_local_datasource.dart';
import '../datasources/remote/calendar_remote_datasource.dart';
import '../services/sync_service.dart';

/// ✨ Concrete Implementation of FocusRepository
class FocusRepositoryImpl implements FocusRepository {
  final CalendarLocalDataSource _local;
  final CalendarRemoteDataSource _remote;
  final NetworkInfo _networkInfo;
  final SyncService _syncService;

  FocusRepositoryImpl({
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

  // 🛡️ บันทึกวันที่ซิงค์ Focus Elements จากเซิร์ฟเวอร์แล้วในเซสชันนี้
  final Set<String> _syncedDates = {};

  String? get _currentUserId => _remote.currentUserId;

  @override
  Future<List<FocusCanvasElement>> getFocusElements(DateTime date) async {
    final uid = _currentUserId;
    if (uid == null) {
      // ignore: deprecated_member_use_from_same_package
      return FocusCanvasRepository.getElements(date);
    }

    // 1. [LOCAL FIRST] อ่านจาก SQLite ประจำเครื่องทันที
    final localList = await _local.focus.getElementsByDate(date, userId: uid);
    if (localList.isNotEmpty) {
      // ignore: deprecated_member_use_from_same_package
      FocusCanvasRepository.saveElements(date, localList);
    }

    // 2. [SERVER SYNC] ดึงจาก Server เฉพาะวันแรกที่เปิดในเซสชันนี้ (ไม่ยิงซ้ำซ้อน)
    final dKey = _dateKey(date);
    final hasInternet = await _networkInfo.isConnected;
    if (hasInternet && !_syncedDates.contains(dKey)) {
      try {
        final serverList = await _remote.focus.getElementsByDate(date, userId: uid);
        await _local.focus.syncFromServer(serverList, userId: uid, forDate: date);
        _syncedDates.add(dKey);
        // ignore: deprecated_member_use_from_same_package
        FocusCanvasRepository.saveElements(date, serverList);
        return serverList;
      } catch (e) {
        debugPrint('⚠️ ดึง Focus Elements จาก Server ไม่สำเร็จ: $e');
      }
    }

    // ignore: deprecated_member_use_from_same_package
    return localList.isNotEmpty ? localList : FocusCanvasRepository.getElements(date);
  }

  @override
  Future<void> saveFocusElements(DateTime date, List<FocusCanvasElement> elements) async {
    // 1. In-memory
    // ignore: deprecated_member_use_from_same_package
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
        _syncService.flushPendingSyncQueue(userId: uid);
      }
    } else {
      _syncService.flushPendingSyncQueue(userId: uid);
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
        _syncService.flushPendingSyncQueue(userId: uid);
      }
    } else {
      _syncService.flushPendingSyncQueue(userId: uid);
    }
  }
}
