import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/widgets/mini_calendar_on_shelf/mini_calendar_on_shelf.dart';
import '../../data/repositories/calendar_repository_impl.dart';
import '../../domain/repositories/calendar_repository.dart';

/// Repository Provider — swap impl ตรงนี้เมื่อเปลี่ยนเป็น Supabase
final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  return CalendarRepositoryImpl();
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
