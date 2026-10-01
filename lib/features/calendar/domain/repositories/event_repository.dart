import '../../../../core/models/calendar_event_model.dart';

abstract interface class EventRepository {
  Future<List<CalendarEvent>> getEventsForDate(DateTime date);
  List<CalendarEvent> getEventsForDateSync(DateTime date);
  Future<void> addEvent(CalendarEvent event);
  Future<void> deleteEvent(CalendarEvent event);
  Future<void> updateEvent(CalendarEvent event);
  Future<void> loadEventsForMonth(DateTime month);
  Future<void> toggleEventCompletion(CalendarEvent event, DateTime targetDate, bool isCompleted);
}

