import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state_provider.dart';

/// 🔐 Auth State Controller (AsyncNotifier)
/// จัดการกระบวนการ Authentication ในภาพรวมตามข้อกำหนด Phase 2 Task 2.3.2
class AuthNotifier extends AsyncNotifier<void> {
  late final AuthRepository _authRepo;

  @override
  FutureOr<void> build() {
    _authRepo = ref.watch(authRepositoryProvider);
  }

  /// เข้าสู่ระบบด้วยอีเมลและรหัสผ่าน
  Future<SignInOutcome> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      final outcome = await _authRepo.signInWithEmail(
        email: email,
        password: password,
      );
      state = const AsyncValue.data(null);
      return outcome;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return SignInOutcome(
        isSuccess: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// สมัครสมาชิกใหม่
  Future<SignUpOutcome> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      final outcome = await _authRepo.signUpWithEmail(
        email: email,
        password: password,
      );
      state = const AsyncValue.data(null);
      return outcome;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return SignUpOutcome(
        isSuccess: false,
        requiresEmailConfirmation: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// เข้าสู่ระบบด้วย Google
  Future<bool> signInWithGoogle() async {
    state = const AsyncValue.loading();
    try {
      final success = await _authRepo.signInWithGoogle();
      state = const AsyncValue.data(null);
      return success;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// ออกจากระบบ
  Future<void> signOut() async {
    state = const AsyncValue.loading();
    try {
      await _authRepo.signOut();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// ขอรีเซ็ตรหัสผ่าน
  Future<String?> resetPassword(String email) async {
    return _authRepo.resetPassword(email);
  }

  /// ส่งลิงก์ยืนยันตัวตนใหม่อีกครั้ง
  Future<String?> resendConfirmation(String email) async {
    return _authRepo.resendConfirmation(email);
  }
}

/// 🌐 Provider สำหรับ AuthNotifier
final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, void>(AuthNotifier.new);
