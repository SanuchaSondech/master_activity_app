import 'package:flutter/foundation.dart';
import '../../../../core/network/network_info.dart';
import '../datasources/local/calendar_local_datasource.dart';
import '../datasources/remote/calendar_remote_datasource.dart';

/// 🔄 Background Sync Engine สำหรับระบาย Outbox ขึ้น Supabase Cloud เมื่อมีอินเทอร์เน็ต
class SyncService {
  final CalendarLocalDataSource _local;
  final CalendarRemoteDataSource _remote;
  final NetworkInfo _networkInfo;

  SyncService({
    CalendarLocalDataSource? localDataSource,
    CalendarRemoteDataSource? remoteDataSource,
    NetworkInfo? networkInfo,
  })  : _local = localDataSource ?? CalendarLocalDataSource(),
        _remote = remoteDataSource ?? CalendarRemoteDataSource(),
        _networkInfo = networkInfo ?? const NetworkInfoImpl();

  /// 🔄 ระบายคิว Outbox ขึ้น Server
  Future<void> flushPendingSyncQueue({String? userId}) async {
    final uid = userId ?? _remote.currentUserId;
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
}
