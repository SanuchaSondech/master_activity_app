import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Riverpod Provider สำหรับแจกจ่าย SupabaseClient ให้กับ Data Layer หรือ Repository
/// รองรับการทำงานเมื่อ Supabase ยังไม่ initialize (เช่น ใน Unit Test หรือโหมด Offline)
final supabaseClientProvider = Provider<SupabaseClient?>((ref) {
  try {
    return Supabase.instance.client;
  } catch (_) {
    return null;
  }
});
