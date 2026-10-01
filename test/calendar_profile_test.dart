import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:master_activity_app/features/calendar/presentation/views/calendar_view.dart';
import 'package:master_activity_app/features/profile/presentation/views/profile_screen.dart';
import 'package:master_activity_app/features/profile/domain/entities/user_profile.dart';
import 'package:master_activity_app/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:master_activity_app/features/profile/presentation/providers/achievement_providers.dart';
import 'package:master_activity_app/features/auth/presentation/providers/auth_state_provider.dart';
import 'package:master_activity_app/features/auth/domain/repositories/auth_repository.dart';

class FakeTestAuthRepository implements AuthRepository {
  bool signOutCalled = false;

  @override
  Future<SignInOutcome> signInWithEmail({
    required String email,
    required String password,
  }) async => const SignInOutcome(isSuccess: true);

  @override
  Future<SignUpOutcome> signUpWithEmail({
    required String email,
    required String password,
  }) async =>
      const SignUpOutcome(isSuccess: true, requiresEmailConfirmation: true);

  @override
  Future<bool> signInWithGoogle() async => true;

  @override
  Future<void> signOut() async {
    signOutCalled = true;
  }

  @override
  Future<String?> resetPassword(String email) async => null;

  @override
  Future<String?> resendConfirmation(String email) async => null;

  @override
  Future<String?> updatePassword(String newPassword) async => null;
}

void main() {
  testWidgets(
    'CalendarScreen renders profile action and triggers sign out modal',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeRepo = FakeTestAuthRepository();

      final router = GoRouter(
        initialLocation: '/calendar',
        routes: [
          GoRoute(
            path: '/calendar',
            builder: (context, state) => const CalendarScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      );

      final testProfile = UserProfile.initial('test_user');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(fakeRepo),
            userProfileProvider.overrideWith(
              () => _MockUserProfileNotifier(testProfile),
            ),
            allQuestsProvider.overrideWithValue([]),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // 1. Verify AppBar and Profile button
      expect(find.byTooltip('ข้อมูลผู้ใช้งาน'), findsOneWidget);

      // 2. Tap profile button to navigate to /profile
      await tester.tap(find.byTooltip('ข้อมูลผู้ใช้งาน'));
      await tester.pumpAndSettle();

      // 3. Verify ProfileScreen contents
      expect(find.text('โปรไฟล์ของฉัน'), findsOneWidget);
      expect(find.text('ตู้เหรียญรางวัลความสำเร็จ'), findsOneWidget);
      expect(find.text('ออกจากระบบ'), findsOneWidget);

      // 4. Scroll to and tap sign out button
      await tester.ensureVisible(find.text('ออกจากระบบ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ออกจากระบบ'));
      await tester.pumpAndSettle();

      // Confirm dialog
      expect(find.text('ยืนยันออกจากระบบ'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'ออกจากระบบ'));
      await tester.pumpAndSettle();

      // 5. Verify fakeRepo.signOut() was invoked
      expect(fakeRepo.signOutCalled, isTrue);
    },
  );
}

class _MockUserProfileNotifier extends UserProfileNotifier {
  final UserProfile _initial;
  _MockUserProfileNotifier(this._initial);

  @override
  Future<UserProfile?> build() async => _initial;
}
