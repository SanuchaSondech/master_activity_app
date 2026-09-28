import '../../../../core/models/calendar_shelf_item_model.dart';

abstract interface class ShelfRepository {
  Future<List<CalendarShelfItem>> getShelfCalendars();
  Future<void> addShelfCalendar(CalendarShelfItem item);
  Future<void> updateShelfCalendar(String calendarId, CalendarShelfItem item);
  Future<void> deleteShelfCalendar(String calendarId);
  Future<void> reorderShelfCalendars(List<String> orderedCalendarIds);
}
