import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../../../core/widgets/mini_calendar_on_shelf/mini_calendar_on_shelf.dart';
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

/// Revision counter — increment เพื่อบอกให้ Provider โหลดข้อมูลใหม่
final eventStoreRevisionProvider = StateProvider<int>((ref) => 0);

/// Events ของวันที่ระบุ — rebuild อัตโนมัติเมื่อ revision เปลี่ยน
final calendarEventsProvider =
    FutureProvider.family<List<CalendarEvent>, DateTime>((ref, date) async {
  ref.watch(eventStoreRevisionProvider); // ฟัง revision
  final repo = ref.watch(calendarRepositoryProvider);
  return repo.getEventsForDate(date);
});

/// Shelf Revision counter — increment เพื่อบอกให้ Shelf rebuild
final shelfRevisionProvider = StateProvider<int>((ref) => 0);

/// Shelf Calendars Provider
final shelfCalendarsProvider = FutureProvider<List<CalendarShelfItem>>((ref) async {
  ref.watch(shelfRevisionProvider); // ฟัง revision
  final repo = ref.watch(calendarRepositoryProvider);
  return repo.getShelfCalendars();
});
