import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile_dto.dart';

/// ☁️ Remote Data Source สำหรับซิงก์ข้อมูลกับ Supabase (`public.profiles`)
class UserProfileRemoteDataSource {
  final SupabaseClient _supabaseClient;

  UserProfileRemoteDataSource({SupabaseClient? supabaseClient})
      : _supabaseClient = supabaseClient ?? Supabase.instance.client;

  /// ดึงข้อมูลโปรไฟล์จาก Supabase
  Future<UserProfileDto?> fetchRemoteProfile(String userId) async {
    try {
      final response = await _supabaseClient
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response != null) {
        return UserProfileDto.fromMap(response);
      }
      return null;
    } catch (e) {
      debugPrint('⚠️ UserProfileRemoteDataSource.fetchRemoteProfile error: $e');
      return null;
    }
  }

  /// อัปเดตข้อมูลขึ้น Supabase
  Future<void> updateRemoteProfile(UserProfileDto profile) async {
    try {
      final payload = profile.toSupabaseMap();
      // อัปเดตแถวข้อมูลของผู้ใช้ตาม id
      await _supabaseClient
          .from('profiles')
          .update(payload)
          .eq('id', profile.id);
      debugPrint('✅ UserProfileRemoteDataSource: updated profile ${profile.id} in Supabase');
    } catch (e) {
      debugPrint('⚠️ UserProfileRemoteDataSource.updateRemoteProfile error: $e');
      // หากยังไม่มีแถว ให้ลอง upsert ดู
      try {
        await _supabaseClient.from('profiles').upsert(profile.toSupabaseMap());
        debugPrint('✅ UserProfileRemoteDataSource: upserted profile ${profile.id} in Supabase');
      } catch (upsertError) {
        debugPrint('⚠️ UserProfileRemoteDataSource fallback upsert error: $upsertError');
      }
    }
  }
}
