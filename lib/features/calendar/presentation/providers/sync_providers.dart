import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/network/supabase_client_provider.dart';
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
