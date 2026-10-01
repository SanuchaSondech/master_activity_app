import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';

/// Remote Data Source Provider สำหรับ Supabase Auth
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return SupabaseAuthRemoteDataSource(supabase);
});

/// Repository Provider สำหรับจัดการ Business Logic ของการ Authentication
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dataSource = ref.watch(authRemoteDataSourceProvider);
  return AuthRepositoryImpl(dataSource);
});

/// Stream Provider สำหรับคอยดักฟังการเปลี่ยนแปลงสถานะ Authentication ของ Supabase
/// (เช่น ผู้ใช้กด Login, Logout หรือ Token ถูกรีเฟรชอัตโนมัติ)
final authStateChangesProvider = StreamProvider<AuthState>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  if (supabase == null) return const Stream.empty();
  return supabase.auth.onAuthStateChange;
});

/// Provider สำหรับดึงข้อมูล User ปัจจุบันที่กำลังล็อกอินอยู่ (ถ้ายังไม่ล็อกอินจะได้ค่าเป็น null)
final currentUserProvider = Provider<User?>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  // คอยเฝ้าดู Stream เพื่อให้อัปเดตค่า User อัตโนมัติเมื่อสถานะเปลี่ยน
  ref.watch(authStateChangesProvider);
  return supabase?.auth.currentUser;
});

/// Provider ช่วยเช็คว่าผู้ใช้ล็อกอินอยู่หรือไม่ (คืนค่า true ถ้าล็อกอินแล้ว, false ถ้ายังไม่ล็อกอิน)
final isAuthenticatedProvider = Provider<bool>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  if (supabase == null) return false;
  // คอยเฝ้าดู Stream เพื่อให้อัปเดตค่า User อัตโนมัติเมื่อสถานะเปลี่ยน
  ref.watch(authStateChangesProvider);
  // ตรวจสอบทั้ง session และ user จาก SupabaseClient แบบ synchronous เพื่อความสดใหม่แม่นยำ
  return supabase.auth.currentSession != null && supabase.auth.currentUser != null;
});

/// StateProvider บันทึกสถานะว่ากำลังอยู่ในโหมดตั้งรหัสผ่านใหม่ (Password Recovery) หรือไม่
final isPasswordRecoveryFlowProvider = StateProvider<bool>((ref) => false);

/// ตัวเชื่อมสัญญาณ (Listenable Adapter) ระหว่าง Stream ของ Supabase กับ GoRouter
/// เพื่อสั่งให้ GoRouter ตรวจสอบสิทธิ์การเข้าถึงหน้าจอใหม่ทันทีเมื่อสถานะ Auth เปลี่ยน
class AuthRefreshListenable extends ChangeNotifier {
  AuthRefreshListenable(Stream<AuthState> stream, Ref ref) {
    stream.listen((data) {
      if (data.event == AuthChangeEvent.passwordRecovery) {
        ref.read(isPasswordRecoveryFlowProvider.notifier).state = true;
      }
      // รีเฟรช provider ทันทีเพื่อให้ค่าใน ref.read() สดใหม่อย่างแน่นอนก่อนที่ GoRouter redirect จะทำงาน
      ref.invalidate(currentUserProvider);
      ref.invalidate(isAuthenticatedProvider);
      // แจ้งเตือนผู้ฟัง (เช่น GoRouter) ให้ทำงานใหม่
      notifyListeners();
    });
  }
}

/// Provider สำหรับส่งตัวเชื่อมสัญญาณ AuthRefreshListenable ให้กับ GoRouter
final authRefreshListenableProvider = Provider<AuthRefreshListenable>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  final stream = supabase?.auth.onAuthStateChange ?? const Stream.empty();
  return AuthRefreshListenable(stream, ref);
});
