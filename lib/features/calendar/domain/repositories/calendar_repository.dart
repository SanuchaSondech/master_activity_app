import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/widgets/mini_calendar_on_shelf/mini_calendar_on_shelf.dart';

/// 📋 Contract ของข้อมูลปฏิทิน — Widget รู้จักแค่ interface นี้
/// ไม่รู้ว่าข้างในเป็น Mock หรือ Supabase
abstract class CalendarRepository {
  Future<List<CalendarEvent>> getEventsForDate(DateTime date);
  List<CalendarEvent> getEventsForDateSync(DateTime date);
  Future<void> addEvent(CalendarEvent event);
  Future<void> deleteEvent(CalendarEvent event);
  Future<void> updateEvent(CalendarEvent event);
  Future<List<CalendarShelfItem>> getShelfCalendars();
  Future<void> addShelfCalendar(CalendarShelfItem item);
  Future<void> updateShelfCalendar(int index, CalendarShelfItem item);
  Future<void> deleteShelfCalendar(int index);
}
