import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// 🌐 Data Layer: Interface สำหรับการติดต่อ Supabase Authentication จากระยะไกล
abstract class AuthRemoteDataSource {
  /// เข้าสู่ระบบด้วยอีเมลและรหัสผ่าน
  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  });

  /// สมัครสมาชิกใหม่ด้วยอีเมลและรหัสผ่าน
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? emailRedirectTo,
  });

  /// เริ่มต้นกระบวนการ OAuth ด้วย Google
  Future<bool> signInWithGoogle();

  /// ออกจากระบบ
  Future<void> signOut();

  /// ส่งลิงก์รีเซ็ตรหัสผ่านไปยังอีเมล
  Future<void> resetPasswordForEmail(String email);

  /// ส่งอีเมลยืนยันตัวตนใหม่อีกครั้ง
  Future<void> resendConfirmationEmail(String email);

  /// อัปเดตรหัสผ่านใหม่ของผู้ใช้ปัจจุบัน
  Future<void> updatePassword(String newPassword);
}

/// 🚀 Implementation จริงที่เรียกใช้ [SupabaseClient]
class SupabaseAuthRemoteDataSource implements AuthRemoteDataSource {
  final SupabaseClient? _supabase;

  SupabaseAuthRemoteDataSource(this._supabase);

  @override
  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) async {
    if (_supabase == null) {
      throw const AuthException('ไม่ได้เชื่อมต่อฐานข้อมูล Supabase (โหมดออฟไลน์)');
    }
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? emailRedirectTo,
  }) async {
    if (_supabase == null) {
      throw const AuthException('ไม่ได้เชื่อมต่อฐานข้อมูล Supabase (โหมดออฟไลน์)');
    }
    return await _supabase.auth.signUp(
      email: email,
      password: password,
      emailRedirectTo: emailRedirectTo ?? 'io.supabase.masteractivityapp://login-callback/',
    );
  }

  @override
  Future<bool> signInWithGoogle() async {
    if (_supabase == null) {
      throw const AuthException('ไม่ได้เชื่อมต่อฐานข้อมูล Supabase (โหมดออฟไลน์)');
    }
    return await _supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb ? null : 'io.supabase.masteractivityapp://login-callback/',
    );
  }

  @override
  Future<void> signOut() async {
    if (_supabase == null) return;
    await _supabase.auth.signOut();
  }

  @override
  Future<void> resetPasswordForEmail(String email) async {
    if (_supabase == null) {
      throw const AuthException('ไม่ได้เชื่อมต่อฐานข้อมูล Supabase (โหมดออฟไลน์)');
    }
    await _supabase.auth.resetPasswordForEmail(
      email,
      redirectTo: kIsWeb ? null : 'io.supabase.masteractivityapp://login-callback/',
    );
  }

  @override
  Future<void> resendConfirmationEmail(String email) async {
    if (_supabase == null) {
      throw const AuthException('ไม่ได้เชื่อมต่อฐานข้อมูล Supabase (โหมดออฟไลน์)');
    }
    await _supabase.auth.resend(
      type: OtpType.signup,
      email: email,
      emailRedirectTo: 'io.supabase.masteractivityapp://login-callback/',
    );
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    if (_supabase == null) {
      throw const AuthException('ไม่ได้เชื่อมต่อฐานข้อมูล Supabase (โหมดออฟไลน์)');
    }
    await _supabase.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }
}
