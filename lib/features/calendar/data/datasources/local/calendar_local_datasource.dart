import '../../../../../core/database/app_database.dart';
import '../../../../../core/models/calendar_event_model.dart';
import '../../../../../core/models/focus_canvas_element_model.dart';
import '../../../../../core/models/calendar_shelf_item_model.dart';
import 'local_completion_datasource.dart';
import 'local_event_datasource.dart';
import 'local_focus_datasource.dart';
import 'local_outbox_datasource.dart';
import 'local_shelf_datasource.dart';

export 'local_completion_datasource.dart';
export 'local_event_datasource.dart';
export 'local_focus_datasource.dart';
export 'local_outbox_datasource.dart';
export 'local_shelf_datasource.dart';

/// 📱 [1. LOCAL LAYER Facade]
/// รวบรวม Sub-DataSources ฝั่ง Local เข้าด้วยกัน:
///   - `shelf`: จัดการเล่มปฏิทิน (`calendars`)
///   - `events`: จัดการกิจกรรมประจำวัน (`calendar_events`)
///   - `completions`: จัดการประวัติการทำเสร็จของกิจกรรมทำซ้ำ (`event_completions`)
///   - `focus`: จัดการกระดานไดอารี่/ของตกแต่ง (`focus_elements`)
///   - `outbox`: จัดการคิวงานค้างส่ง (`local_pending_changes`)
class CalendarLocalDataSource {
  final LocalShelfDataSource shelf;
  final LocalEventDataSource events;
  final LocalCompletionDataSource completions;
  final LocalFocusDataSource focus;
  final LocalOutboxDataSource outbox;

  CalendarLocalDataSource({
    LocalShelfDataSource? shelf,
    LocalEventDataSource? events,
    LocalCompletionDataSource? completions,
    LocalFocusDataSource? focus,
    LocalOutboxDataSource? outbox,
    AppDatabase? dbHelper,
  })  : outbox = outbox ?? LocalOutboxDataSource(dbHelper: dbHelper),
        shelf = shelf ??
            LocalShelfDataSource(
              dbHelper: dbHelper,
              outbox: outbox ?? LocalOutboxDataSource(dbHelper: dbHelper),
            ),
        events = events ??
            LocalEventDataSource(
              dbHelper: dbHelper,
              outbox: outbox ?? LocalOutboxDataSource(dbHelper: dbHelper),
            ),
        completions = completions ??
            LocalCompletionDataSource(
              dbHelper: dbHelper,
              outbox: outbox ?? LocalOutboxDataSource(dbHelper: dbHelper),
            ),
        focus = focus ??
            LocalFocusDataSource(
              dbHelper: dbHelper,
              outbox: outbox ?? LocalOutboxDataSource(dbHelper: dbHelper),
            );

  // ===========================================================================
  // 🪵 Convenience Delegates for Shelf
  // ===========================================================================
  Future<List<CalendarShelfItem>> getCalendars({required String userId}) =>
      shelf.getCalendars(userId: userId);

  Future<void> insertCalendar(CalendarShelfItem item, {required String userId}) =>
      shelf.insertCalendar(item, userId: userId);

  Future<void> updateCalendar(CalendarShelfItem item, {required String userId}) =>
      shelf.updateCalendar(item, userId: userId);

  Future<void> deleteCalendar(String calendarId) =>
      shelf.deleteCalendar(calendarId);

  // ===========================================================================
  // 📅 Convenience Delegates for Events
  // ===========================================================================
  Future<List<CalendarEvent>> getEventsForMonth(DateTime month, {required String userId}) =>
      events.getEventsForMonth(month, userId: userId);

  Future<List<CalendarEvent>> getEventsForDate(DateTime date, {required String userId}) =>
      events.getEventsForDate(date, userId: userId);

  Future<void> insertEvent(CalendarEvent event, {required String userId}) =>
      events.insertEvent(event, userId: userId);

  Future<void> updateEvent(CalendarEvent event, {required String userId}) =>
      events.updateEvent(event, userId: userId);

  Future<void> deleteEvent(String eventId) =>
      events.deleteEvent(eventId);

  // ===========================================================================
  // ✨ Convenience Delegates for Focus Elements
  // ===========================================================================
  Future<List<FocusCanvasElement>> getFocusElements(DateTime date, {required String userId}) =>
      focus.getElementsByDate(date, userId: userId);

  Future<void> saveFocusElement(FocusCanvasElement element, {required String userId}) =>
      focus.saveElement(element, userId: userId);

  Future<void> deleteFocusElement(String elementId) =>
      focus.deleteElement(elementId);

  // ===========================================================================
  // 📦 Convenience Delegates for Outbox
  // ===========================================================================
  Future<List<Map<String, dynamic>>> getPendingChanges() =>
      outbox.getPendingChanges();

  Future<void> removePendingChange(String changeId) =>
      outbox.removePendingChange(changeId);
}
