import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../domain/repositories/calendar_repository.dart';
import '../../domain/repositories/event_repository.dart';
import 'sync_providers.dart';

/// 📅 Event Repository Provider
final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return ref.watch(calendarRepositoryProvider);
});

/// Revision counter — increment เพื่อบอกให้ Provider โหลดข้อมูลใหม่
final eventStoreRevisionProvider = StateProvider<int>((ref) => 0);

/// Events ของวันที่ระบุ — rebuild อัตโนมัติเมื่อ revision เปลี่ยน
final calendarEventsProvider =
    FutureProvider.family<List<CalendarEvent>, DateTime>((ref, rawDate) async {
  final date = DateTime(rawDate.year, rawDate.month, rawDate.day);
  ref.watch(eventStoreRevisionProvider); // ฟัง revision
  final repo = ref.watch(calendarRepositoryProvider);
  return repo.getEventsForDate(date);
});
