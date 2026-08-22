import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Riverpod Provider สำหรับแจกจ่าย SupabaseClient ให้กับ Data Layer หรือ Repository
/// ช่วยให้การทำ Unit Test และ Mock ข้อมูลทำได้ง่ายโดยไม่ต้องสร้าง Client ซ้ำ
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});
