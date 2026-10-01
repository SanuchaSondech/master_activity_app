import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:master_activity_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:master_activity_app/features/auth/data/repositories/auth_repository_impl.dart';

class FakeAuthRemoteDataSource implements AuthRemoteDataSource {
  bool failWithNotConfirmed = false;
  bool failWithInvalidCredentials = false;
  bool failWithAlreadyExists = false;
  bool failWithRateLimit = false;
  bool signUpHasSession = false;
  bool signOutCalled = false;
  bool resendCalled = false;

  @override
  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) async {
    if (failWithNotConfirmed) {
      throw const AuthException('Email not confirmed');
    }
    if (failWithInvalidCredentials) {
      throw const AuthException('Invalid login credentials');
    }
    return AuthResponse(
      session: Session(
        accessToken: 'token-123',
        tokenType: 'bearer',
        user: const User(
          id: 'u-1',
          appMetadata: {},
          userMetadata: {},
          aud: 'authenticated',
          createdAt: '2026-09-17',
        ),
      ),
      user: const User(
        id: 'u-1',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: '2026-09-17',
      ),
    );
  }

  @override
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? emailRedirectTo,
  }) async {
    if (failWithAlreadyExists) {
      throw const AuthException('User already registered');
    }
    if (failWithRateLimit) {
      throw const AuthException('email rate limit exceeded');
    }
    return AuthResponse(
      session: signUpHasSession
          ? Session(
              accessToken: 'token-123',
              tokenType: 'bearer',
              user: const User(
                id: 'u-1',
                appMetadata: {},
                userMetadata: {},
                aud: 'authenticated',
                createdAt: '2026-09-17',
              ),
            )
          : null,
      user: const User(
        id: 'u-1',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: '2026-09-17',
      ),
    );
  }

  @override
  Future<bool> signInWithGoogle() async => true;

  @override
  Future<void> signOut() async {
    signOutCalled = true;
  }

  @override
  Future<void> resetPasswordForEmail(String email) async {}

  @override
  Future<void> resendConfirmationEmail(String email) async {
    resendCalled = true;
  }

  bool updatePasswordCalled = false;
  bool failUpdatePassword = false;

  @override
  Future<void> updatePassword(String newPassword) async {
    if (failUpdatePassword) {
      throw const AuthException('Password should be at least 6 characters');
    }
    updatePasswordCalled = true;
  }
}

void main() {
  group('AuthRepository Tests with Confirm Email Flow', () {
    late FakeAuthRemoteDataSource fakeDataSource;
    late AuthRepositoryImpl repository;

    setUp(() {
      fakeDataSource = FakeAuthRemoteDataSource();
      repository = AuthRepositoryImpl(fakeDataSource);
    });

    test('signUpWithEmail flags requiresEmailConfirmation when session is null', () async {
      fakeDataSource.signUpHasSession = false;
      final outcome = await repository.signUpWithEmail(
        email: 'cat@story.com',
        password: 'password123',
      );

      expect(outcome.isSuccess, isTrue);
      expect(outcome.requiresEmailConfirmation, isTrue);
      expect(outcome.errorMessage, isNull);
    });

    test('signUpWithEmail reports error when user already registered', () async {
      fakeDataSource.failWithAlreadyExists = true;
      final outcome = await repository.signUpWithEmail(
        email: 'cat@story.com',
        password: 'password123',
      );

      expect(outcome.isSuccess, isFalse);
      expect(outcome.errorMessage, contains('มีผู้ลงทะเบียนไว้แล้ว'));
    });

    test('signUpWithEmail translates email rate limit error to friendly Thai', () async {
      fakeDataSource.failWithRateLimit = true;
      final outcome = await repository.signUpWithEmail(
        email: 'cat@story.com',
        password: 'password123',
      );

      expect(outcome.isSuccess, isFalse);
      expect(outcome.errorMessage, contains('ระบบส่งอีเมลบ่อยเกินไป'));
    });

    test('signInWithEmail flags emailNotConfirmed when Supabase throws not confirmed', () async {
      fakeDataSource.failWithNotConfirmed = true;
      final outcome = await repository.signInWithEmail(
        email: 'cat@story.com',
        password: 'password123',
      );

      expect(outcome.isSuccess, isFalse);
      expect(outcome.emailNotConfirmed, isTrue);
      expect(outcome.errorMessage, contains('ยังไม่ได้ยืนยันตัวตน'));
    });

    test('signInWithEmail reports clean Thai error on invalid credentials', () async {
      fakeDataSource.failWithInvalidCredentials = true;
      final outcome = await repository.signInWithEmail(
        email: 'cat@story.com',
        password: 'wrongpassword',
      );

      expect(outcome.isSuccess, isFalse);
      expect(outcome.emailNotConfirmed, isFalse);
      expect(outcome.errorMessage, contains('อีเมลหรือรหัสผ่านไม่ถูกต้อง'));
    });

    test('resendConfirmation triggers datasource and returns null on success', () async {
      final res = await repository.resendConfirmation('cat@story.com');
      expect(res, isNull);
      expect(fakeDataSource.resendCalled, isTrue);
    });

    test('signOut triggers datasource', () async {
      await repository.signOut();
      expect(fakeDataSource.signOutCalled, isTrue);
    });

    test('updatePassword calls datasource and returns null on success', () async {
      final res = await repository.updatePassword('newSecretPassword123');
      expect(res, isNull);
      expect(fakeDataSource.updatePasswordCalled, isTrue);
    });

    test('updatePassword returns translated Thai error on failure', () async {
      fakeDataSource.failUpdatePassword = true;
      final res = await repository.updatePassword('123');
      expect(res, contains('รหัสผ่านต้องมีความยาวอย่างน้อย 6 ตัวอักษร'));
    });
  });
}
