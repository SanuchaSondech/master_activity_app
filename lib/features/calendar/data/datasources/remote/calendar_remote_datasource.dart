import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../../core/models/calendar_event_model.dart';
import '../../../../../core/models/focus_canvas_element_model.dart';
import '../../../../../core/models/calendar_shelf_item_model.dart';
import 'remote_event_datasource.dart';
import 'remote_focus_datasource.dart';
import 'remote_shelf_datasource.dart';
import 'remote_sync_processor.dart';

export 'remote_event_datasource.dart';
export 'remote_focus_datasource.dart';
export 'remote_shelf_datasource.dart';
export 'remote_sync_processor.dart';

/// ☁️ [2. SERVER LAYER Facade]
/// รวบรวม Sub-DataSources ฝั่ง Remote (Supabase) เข้าด้วยกัน:
///   - `shelf`: จัดการเล่มปฏิทิน (`calendars`)
///   - `events`: จัดการกิจกรรมประจำวัน (`calendar_events`)
///   - `focus`: จัดการกระดานไดอารี่/ของตกแต่ง (`focus_elements`)
///   - `sync`: จัดการส่งคิว Outbox ขึ้น Cloud (`local_pending_changes`)
class CalendarRemoteDataSource {
  final SupabaseClient? supabase;
  final RemoteShelfDataSource shelf;
  final RemoteEventDataSource events;
  final RemoteFocusDataSource focus;
  final RemoteSyncProcessor sync;

  CalendarRemoteDataSource({
    this.supabase,
    RemoteShelfDataSource? shelf,
    RemoteEventDataSource? events,
    RemoteFocusDataSource? focus,
    RemoteSyncProcessor? sync,
  })  : shelf = shelf ?? RemoteShelfDataSource(supabase: supabase),
        events = events ?? RemoteEventDataSource(supabase: supabase),
        focus = focus ?? RemoteFocusDataSource(supabase: supabase),
        sync = sync ?? RemoteSyncProcessor(supabase: supabase);

  /// ดึง UID ของผู้ใช้ปัจจุบัน
  String? get currentUserId => supabase?.auth.currentUser?.id;

  // ===========================================================================
  // 🪵 Convenience Delegates for Shelf
  // ===========================================================================
  Future<List<CalendarShelfItem>> getCalendars({String? userId}) {
    final uid = userId ?? currentUserId;
    if (uid == null) return Future.value([]);
    return shelf.getCalendars(userId: uid);
  }

  Future<CalendarShelfItem> insertCalendar(CalendarShelfItem item, {String? userId}) {
    final uid = userId ?? currentUserId;
    if (uid == null) throw StateError('User must be authenticated');
    return shelf.insertCalendar(item, userId: uid);
  }

  Future<void> updateCalendar(CalendarShelfItem item, {String? userId}) {
    final uid = userId ?? currentUserId;
    if (uid == null) throw StateError('User must be authenticated');
    return shelf.updateCalendar(item, userId: uid);
  }

  Future<void> deleteCalendar(String calendarId, {String? userId}) {
    final uid = userId ?? currentUserId;
    if (uid == null) throw StateError('User must be authenticated');
    return shelf.deleteCalendar(calendarId, userId: uid);
  }

  // ===========================================================================
  // 📅 Convenience Delegates for Events
  // ===========================================================================
  Future<List<CalendarEvent>> getEventsForMonth(DateTime month, {String? userId}) {
    final uid = userId ?? currentUserId;
    if (uid == null) return Future.value([]);
    return events.getEventsForMonth(month, userId: uid);
  }

  Future<List<CalendarEvent>> getEventsForDate(DateTime date, {String? userId}) {
    final uid = userId ?? currentUserId;
    if (uid == null) return Future.value([]);
    return events.getEventsForDate(date, userId: uid);
  }

  Future<CalendarEvent> insertEvent(CalendarEvent event, {String? userId}) {
    final uid = userId ?? currentUserId;
    if (uid == null) throw StateError('User must be authenticated');
    return events.insertEvent(event, userId: uid);
  }

  Future<void> updateEvent(CalendarEvent event, {String? userId}) {
    final uid = userId ?? currentUserId;
    if (uid == null) throw StateError('User must be authenticated');
    return events.updateEvent(event, userId: uid);
  }

  Future<void> deleteEvent(String eventId, {String? userId}) {
    final uid = userId ?? currentUserId;
    if (uid == null) throw StateError('User must be authenticated');
    return events.deleteEvent(eventId, userId: uid);
  }

  Future<List<Map<String, dynamic>>> getCompletionsForMonth(DateTime month, {String? userId}) {
    final uid = userId ?? currentUserId;
    if (uid == null) return Future.value([]);
    return events.getCompletionsForMonth(month, userId: uid);
  }

  // ===========================================================================
  // ✨ Convenience Delegates for Focus Elements
  // ===========================================================================
  Future<List<FocusCanvasElement>> getFocusElements(DateTime date, {String? userId}) {
    final uid = userId ?? currentUserId;
    if (uid == null) return Future.value([]);
    return focus.getElementsByDate(date, userId: uid);
  }

  Future<void> saveFocusElement(FocusCanvasElement element, {String? userId}) {
    final uid = userId ?? currentUserId;
    if (uid == null) throw StateError('User must be authenticated');
    return focus.saveElement(element, userId: uid);
  }

  Future<void> deleteFocusElement(String elementId, {String? userId}) {
    final uid = userId ?? currentUserId;
    if (uid == null) throw StateError('User must be authenticated');
    return focus.deleteElement(elementId, userId: uid);
  }

  // ===========================================================================
  // 🔄 Convenience Delegates for Outbox Sync
  // ===========================================================================
  Future<void> processPendingMutation(Map<String, dynamic> change, {String? userId}) {
    final uid = userId ?? currentUserId;
    if (uid == null) return Future.value();
    return sync.processPendingMutation(change, userId: uid);
  }
}
