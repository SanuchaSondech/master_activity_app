import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/models/focus_canvas_element_model.dart';
import '../../../../core/widgets/mini_calendar_on_shelf/mini_calendar_on_shelf.dart';

/// 📋 Contract สัญญา Interface ของข้อมูลปฏิทิน — Widget รู้จักแค่ interface นี้
abstract interface class CalendarRepository {
  Future<List<CalendarEvent>> getEventsForDate(DateTime date);
  List<CalendarEvent> getEventsForDateSync(DateTime date);
  Future<void> addEvent(CalendarEvent event);
  Future<void> deleteEvent(CalendarEvent event);
  Future<void> updateEvent(CalendarEvent event);
  Future<List<CalendarShelfItem>> getShelfCalendars();
  Future<void> addShelfCalendar(CalendarShelfItem item);
  Future<void> updateShelfCalendar(int index, CalendarShelfItem item, {String? calendarId});
  Future<void> deleteShelfCalendar(int index, {String? calendarId});
  Future<void> reorderShelfCalendars(int oldIndex, int newIndex);

  // ✨ Focus Canvas Elements (กระดานไดอารี่/ของตกแต่ง)
  Future<List<FocusCanvasElement>> getFocusElements(DateTime date);
  Future<void> saveFocusElements(DateTime date, List<FocusCanvasElement> elements);
  Future<void> deleteFocusElement(String elementId);
}
