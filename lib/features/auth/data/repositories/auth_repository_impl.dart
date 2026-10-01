import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/errors.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

/// 🚀 Implementation ของ AuthRepository พร้อมระบบแปลข้อผิดพลาดเป็นภาษาไทย
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _dataSource;

  AuthRepositoryImpl(this._dataSource);

  @override
  Future<SignInOutcome> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dataSource.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        return const SignInOutcome(isSuccess: true);
      }
      return const SignInOutcome(
        isSuccess: false,
        errorMessage: 'ไม่พบข้อมูลผู้ใช้งานในระบบ',
      );
    } on AuthException catch (e) {
      final msg = e.message.toLowerCase();
      final isNotConfirmed = msg.contains('email not confirmed') || msg.contains('not confirmed');
      return SignInOutcome(
        isSuccess: false,
        emailNotConfirmed: isNotConfirmed,
        errorMessage: _formatAuthException(e),
      );
    } catch (e) {
      return SignInOutcome(isSuccess: false, errorMessage: 'เกิดข้อผิดพลาด: $e');
    }
  }

  @override
  Future<SignUpOutcome> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dataSource.signUp(
        email: email,
        password: password,
      );

      final user = response.user;
      final session = response.session;

      if (user != null) {
        // หากเปิด Confirm email ใน Supabase session จะเป็น null จนกว่าจะกดยืนยันในอีเมล
        final requiresConfirmation = session == null;
        return SignUpOutcome(
          isSuccess: true,
          requiresEmailConfirmation: requiresConfirmation,
        );
      }

      return const SignUpOutcome(
        isSuccess: false,
        requiresEmailConfirmation: false,
        errorMessage: 'ไม่สามารถสร้างบัญชีผู้ใช้ได้ กรุณาลองใหม่อีกครั้ง',
      );
    } on AuthException catch (e) {
      return SignUpOutcome(
        isSuccess: false,
        requiresEmailConfirmation: false,
        errorMessage: _formatAuthException(e),
      );
    } catch (e) {
      return SignUpOutcome(
        isSuccess: false,
        requiresEmailConfirmation: false,
        errorMessage: 'เกิดข้อผิดพลาด: $e',
      );
    }
  }

  @override
  Future<bool> signInWithGoogle() async {
    try {
      return await _dataSource.signInWithGoogle();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> signOut() async {
    await _dataSource.signOut();
  }

  @override
  Future<String?> resetPassword(String email) async {
    try {
      await _dataSource.resetPasswordForEmail(email);
      return null; // สำเร็จ
    } on AuthException catch (e) {
      return _formatAuthException(e);
    } catch (e) {
      return 'เกิดข้อผิดพลาด: $e';
    }
  }

  @override
  Future<String?> resendConfirmation(String email) async {
    try {
      await _dataSource.resendConfirmationEmail(email);
      return null; // สำเร็จ
    } on AuthException catch (e) {
      return _formatAuthException(e);
    } catch (e) {
      return 'เกิดข้อผิดพลาด: $e';
    }
  }

  @override
  Future<String?> updatePassword(String newPassword) async {
    try {
      await _dataSource.updatePassword(newPassword);
      return null; // สำเร็จ
    } on AuthException catch (e) {
      return _formatAuthException(e);
    } catch (e) {
      return 'เกิดข้อผิดพลาด: $e';
    }
  }

  /// 💬 แปลงข้อผิดพลาดจาก Supabase Auth ให้เป็นภาษาไทยผ่าน AppErrorHandler
  String _formatAuthException(AuthException e) {
    return AppErrorHandler.handleAuthException(e).message;
  }
}
