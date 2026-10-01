import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/features/profile/domain/entities/user_profile.dart';
import 'package:master_activity_app/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:master_activity_app/features/profile/presentation/widgets/birthday_wheel_dialog.dart';
import 'package:master_activity_app/features/profile/presentation/widgets/profile_hero_header.dart';

void main() {
  testWidgets('ProfileHeroHeader renders display name, title, level, and birthday',
      (WidgetTester tester) async {
    final testProfile = UserProfile(
      id: 'test_user_hero',
      displayName: 'เจ้าเหมียวพเนจร',
      equippedTitle: 'ยอดนักจัดการเวลา',
      currentLevel: 3,
      currentExp: 240,
      birthday: DateTime(1998, 4, 15),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userProfileProvider.overrideWith(() => _MockUserProfileNotifier(testProfile)),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: ProfileHeroHeader(profile: testProfile),
          ),
        ),
      ),
    );

    // ตรวจสอบชื่อ
    expect(find.text('เจ้าเหมียวพเนจร'), findsOneWidget);
    // ตรวจสอบฉายา
    expect(find.text('ยอดนักจัดการเวลา'), findsOneWidget);
    // ตรวจสอบเลเวล
    expect(find.text('Lv.3'), findsOneWidget);
    // ตรวจสอบ EXP (240 % 100 = 40)
    expect(find.text('40 / 100 EXP'), findsOneWidget);
    // ตรวจสอบวันเกิด (15 เม.ย. 2541)
    expect(find.textContaining('15 เม.ย.'), findsOneWidget);
  });

  testWidgets('BirthdayWheelDialog displays confirmation and cancel buttons',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BirthdayWheelDialog(
            initialDate: DateTime(2000, 1, 1),
          ),
        ),
      ),
    );

    expect(find.text('เลือกวันเกิดของคุณ'), findsOneWidget);
    expect(find.text('บันทึกวันเกิด'), findsOneWidget);
    expect(find.text('ยกเลิก'), findsOneWidget);
  });
}

class _MockUserProfileNotifier extends UserProfileNotifier {
  final UserProfile _initial;
  _MockUserProfileNotifier(this._initial);

  @override
  Future<UserProfile?> build() async => _initial;
}
