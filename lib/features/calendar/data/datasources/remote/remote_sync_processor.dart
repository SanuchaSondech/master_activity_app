import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';

/// 🔄 Data Source จัดการซิงค์ Mutation จาก Outbox Queue ขึ้น Supabase Cloud
class RemoteSyncProcessor {
  final SupabaseClient? supabase;

  RemoteSyncProcessor({this.supabase});

  /// ประมวลผลและส่ง Mutation เดี่ยวขึ้น Supabase
  Future<void> processPendingMutation(
    Map<String, dynamic> change, {
    required String userId,
  }) async {
    final client = supabase;
    if (client == null) return;

    final String tableName = change['table_name'] as String;
    final String recordId = change['record_id'] as String;
    final String action = change['action'] as String;
    final String? payloadJson = change['payload_json'] as String?;

    if (action == 'DELETE') {
      await client
          .from(tableName)
          .delete()
          .eq('id', recordId)
          .eq('user_id', userId);
    } else if (payloadJson != null) {
      final Map<String, dynamic> payload =
          jsonDecode(payloadJson) as Map<String, dynamic>;
      payload['user_id'] = userId;

      // 🛡️ ปรับ Type ให้ตรงกับ Postgres Schema ก่อนส่ง (SQLite ใช้ 0/1 แทน boolean)
      if (tableName == 'calendar_events') {
        if (payload.containsKey('is_all_day')) {
          payload['is_all_day'] = payload['is_all_day'] == 1 || payload['is_all_day'] == true;
        }
        if (payload.containsKey('is_completed')) {
          payload['is_completed'] = payload['is_completed'] == 1 || payload['is_completed'] == true;
        }
        payload.remove('calendar_name');
      }

      if (action == 'INSERT') {
        await client.from(tableName).upsert(payload);
      } else if (action == 'UPDATE') {
        await client
            .from(tableName)
            .update(payload)
            .eq('id', recordId)
            .eq('user_id', userId);
      }
    }
  }
}
