import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../../../core/models/calendar_event_model.dart';

/// 📅 Data Source จัดการตาราง `calendar_events` บน Supabase Cloud
class RemoteEventDataSource {
  final SupabaseClient? supabase;
  static const _uuid = Uuid();

  RemoteEventDataSource({this.supabase});

  /// ดึงกิจกรรมทั้งเดือนจาก Supabase (รวมทั้ง Regular Events และ Recurring Master Events ที่ยังมีผล)
  Future<List<CalendarEvent>> getEventsForMonth(
    DateTime month, {
    required String userId,
  }) async {
    final client = supabase;
    if (client == null) return [];

    final String startOfMonth =
        '${month.year.toString().padLeft(4, '0')}-${month.month.toString().padLeft(2, '0')}-01';
    final DateTime nextMonth = DateTime(month.year, month.month + 1, 1);
    final String endOfMonth =
        '${nextMonth.year.toString().padLeft(4, '0')}-${nextMonth.month.toString().padLeft(2, '0')}-01';

    // 1. ดึง Regular Events ในเดือนนี้
    final regularRes = await client
        .from('calendar_events')
        .select('*, calendars(title)')
        .eq('user_id', userId)
        .isFilter('recurrence_type', null)
        .gte('event_date', startOfMonth)
        .lt('event_date', endOfMonth)
        .order('event_date', ascending: true);

    // 2. ดึง Recurring Master Events ที่สร้างก่อนหรือในเดือนนี้ และยังไม่หมดอายุ
    final recurringRes = await client
        .from('calendar_events')
        .select('*, calendars(title)')
        .eq('user_id', userId)
        .not('recurrence_type', 'is', null)
        .lt('event_date', endOfMonth)
        .or('recurrence_until.is.null,recurrence_until.gte.$startOfMonth')
        .order('event_date', ascending: true);

    final List<CalendarEvent> allEvents = [];
    final seenIds = <String>{};

    for (final json in [...(regularRes as List), ...(recurringRes as List)]) {
      final ev = CalendarEvent.fromMap(json);
      if (seenIds.add(ev.id)) {
        allEvents.add(ev);
      }
    }

    return allEvents;
  }

  /// 🔄 ดึงประวัติ event_completions ของเดือนที่ระบุจาก Supabase
  Future<List<Map<String, dynamic>>> getCompletionsForMonth(
    DateTime month, {
    required String userId,
  }) async {
    final client = supabase;
    if (client == null) return [];

    final String startOfMonth =
        '${month.year.toString().padLeft(4, '0')}-${month.month.toString().padLeft(2, '0')}-01';
    final DateTime nextMonth = DateTime(month.year, month.month + 1, 1);
    final String endOfMonth =
        '${nextMonth.year.toString().padLeft(4, '0')}-${nextMonth.month.toString().padLeft(2, '0')}-01';

    final response = await client
        .from('event_completions')
        .select()
        .gte('completed_date', startOfMonth)
        .lt('completed_date', endOfMonth);

    return List<Map<String, dynamic>>.from(response as List);
  }

  /// ดึงกิจกรรมเฉพาะวันจาก Supabase
  Future<List<CalendarEvent>> getEventsForDate(
    DateTime date, {
    required String userId,
  }) async {
    final client = supabase;
    if (client == null) return [];

    final String dateStr =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    final response = await client
        .from('calendar_events')
        .select('*, calendars(title)')
        .eq('user_id', userId)
        .eq('event_date', dateStr)
        .order('start_time', ascending: true);

    return (response as List).map((json) => CalendarEvent.fromMap(json)).toList();
  }

  /// เพิ่มกิจกรรมใหม่ขึ้น Supabase
  Future<CalendarEvent> insertEvent(
    CalendarEvent event, {
    required String userId,
  }) async {
    final client = supabase;
    if (client == null) {
      throw StateError('Supabase client is uninitialized');
    }

    final String id = event.id.isNotEmpty ? event.id : _uuid.v4();
    final map = event.toMap(userId: userId);
    map['id'] = id;

    final response = await client
        .from('calendar_events')
        .insert(map)
        .select('*, calendars(title)')
        .single();

    return CalendarEvent.fromMap(response);
  }

  /// แก้ไขกิจกรรมบน Supabase
  Future<void> updateEvent(
    CalendarEvent event, {
    required String userId,
  }) async {
    final client = supabase;
    if (client == null) {
      throw StateError('Supabase client is uninitialized');
    }

    final map = event.toMap(userId: userId);

    await client
        .from('calendar_events')
        .update(map)
        .eq('id', event.id)
        .eq('user_id', userId);
  }

  /// ลบกิจกรรมบน Supabase
  Future<void> deleteEvent(
    String eventId, {
    required String userId,
  }) async {
    final client = supabase;
    if (client == null) {
      throw StateError('Supabase client is uninitialized');
    }

    await client
        .from('calendar_events')
        .delete()
        .eq('id', eventId)
        .eq('user_id', userId);
  }
}
