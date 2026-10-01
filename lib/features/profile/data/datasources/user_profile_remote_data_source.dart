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
      await _supabaseClient.from('profiles').upsert(profile.toMap());
    } catch (e) {
      debugPrint('⚠️ UserProfileRemoteDataSource.updateRemoteProfile error: $e');
      // ยอมรับความล้มเหลวแบบ Graceful Degradation เนื่องจากมี Outbox Queue รองรับ
    }
  }
}
