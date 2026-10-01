import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/models/focus_canvas_element_model.dart';
import '../../../calendar/presentation/providers/calendar_providers.dart';
import '../../../profile/presentation/providers/achievement_providers.dart';
import '../../../profile/presentation/providers/user_profile_provider.dart';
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

  /// 🧹 ล้างแคชในหน่วยความจำ (RAM) ทั้งหมดของ Repositories และ Static Maps
  void _clearAllMemoryCaches() {
    try {
      ref.read(calendarRepositoryProvider).clearAllCache();
    } catch (_) {}
    try {
      ref.read(userProfileRepositoryProvider).clearCache();
    } catch (_) {}
    // ignore: deprecated_member_use_from_same_package
    FocusCanvasRepository.clearAll();
  }

  /// 🔄 รีเซ็ต Providers สำคัญเพื่อล้าง RAM Cache ของ Riverpod
  void _invalidateAllUserData() {
    ref.invalidate(calendarRepositoryProvider);
    ref.invalidate(shelfCalendarsProvider);
    ref.invalidate(userProfileProvider);
    ref.invalidate(userProfileRepositoryProvider);
    ref.invalidate(achievementProgressMapProvider);
    ref.invalidate(eventStoreRevisionProvider);
  }

  /// เข้าสู่ระบบด้วยอีเมลและรหัสผ่าน
  Future<SignInOutcome> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      // เคลียร์แคชเดิมในหน่วยความจำก่อนล็อกอินบัญชีใหม่
      _clearAllMemoryCaches();

      final outcome = await _authRepo.signInWithEmail(
        email: email,
        password: password,
      );

      if (outcome.isSuccess) {
        _invalidateAllUserData();
      }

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
      _clearAllMemoryCaches();
      final success = await _authRepo.signInWithGoogle();
      if (success) {
        _invalidateAllUserData();
      }
      state = const AsyncValue.data(null);
      return success;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// ออกจากระบบ พร้อมล้างข้อมูล SQLite และ Memory ในเครื่อง
  Future<void> signOut() async {
    state = const AsyncValue.loading();
    try {
      // 1. ส่งการเปลี่ยนแปลงที่ค้างอยู่ขึ้น Supabase ให้เสร็จสิ้นก่อนถ้ามีเน็ต
      try {
        final syncService = ref.read(syncServiceProvider);
        await syncService.flushPendingSyncQueue();
      } catch (e) {
        debugPrint('⚠️ Flush before sign out error: $e');
      }

      // 2. ล้างข้อมูลทั้งหมดในเครื่อง SQLite ป้องกันข้อมูลผู้ใช้เดิมตกค้าง
      try {
        await AppDatabase.instance.clearAll();
      } catch (e) {
        debugPrint('⚠️ Clear local database error: $e');
      }

      // 3. ออกจากระบบที่ Supabase Auth
      await _authRepo.signOut();

      // 4. ล้างแคชในหน่วยความจำ (RAM) ทั้งหมด
      _clearAllMemoryCaches();

      // 5. รีเซ็ต Providers สำคัญทั้งหมดเพื่อให้ผู้ใช้ใหม่/การล็อกอินถัดไปเริ่มต้นจากข้อมูลสดใหม่
      _invalidateAllUserData();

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
