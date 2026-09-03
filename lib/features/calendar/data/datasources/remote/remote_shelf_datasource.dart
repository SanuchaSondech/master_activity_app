import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../../../core/widgets/mini_calendar_on_shelf/calendar_shelf.dart';

/// 🪵 Data Source จัดการตาราง `calendars` บน Supabase Cloud
class RemoteShelfDataSource {
  final SupabaseClient? supabase;
  static const _uuid = Uuid();

  RemoteShelfDataSource({this.supabase});

  /// ดึงเล่มปฏิทินทั้งหมดของผู้ใช้จาก Supabase
  Future<List<CalendarShelfItem>> getCalendars({required String userId}) async {
    final client = supabase;
    if (client == null) return [];

    final response = await client
        .from('calendars')
        .select()
        .eq('user_id', userId)
        .order('order_index', ascending: true);

    return (response as List).map((json) => CalendarShelfItem.fromMap(json)).toList();
  }

  /// เพิ่มเล่มปฏิทินใหม่ขึ้น Supabase
  Future<CalendarShelfItem> insertCalendar(
    CalendarShelfItem item, {
    required String userId,
  }) async {
    final client = supabase;
    if (client == null) {
      throw StateError('Supabase client is uninitialized');
    }

    final String id = item.id ?? _uuid.v4();
    final map = item.toMap(userId: userId);
    map['id'] = id;

    final response = await client
        .from('calendars')
        .insert(map)
        .select()
        .single();

    return CalendarShelfItem.fromMap(response);
  }

  /// แก้ไขเล่มปฏิทินบน Supabase
  Future<void> updateCalendar(
    CalendarShelfItem item, {
    required String userId,
  }) async {
    if (item.id == null) return;
    final client = supabase;
    if (client == null) {
      throw StateError('Supabase client is uninitialized');
    }

    final map = item.toMap(userId: userId);

    await client
        .from('calendars')
        .update(map)
        .eq('id', item.id!)
        .eq('user_id', userId);
  }

  /// ลบเล่มปฏิทินบน Supabase
  Future<void> deleteCalendar(
    String calendarId, {
    required String userId,
  }) async {
    final client = supabase;
    if (client == null) {
      throw StateError('Supabase client is uninitialized');
    }

    await client
        .from('calendars')
        .delete()
        .eq('id', calendarId)
        .eq('user_id', userId);
  }
}
