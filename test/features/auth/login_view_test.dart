import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/features/auth/presentation/views/login_view.dart';

void main() {
  testWidgets('LoginView renders Castle Auth V12.4 components correctly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: LoginView(),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Verify Brand title & subtitle
    expect(find.text('Master Activity'), findsOneWidget);
    expect(find.text('บันทึกกิจกรรมและปฏิทินประจำวัน'), findsOneWidget);

    // Verify Mode Switcher tabs
    expect(find.text('เข้าสู่ระบบ'), findsOneWidget); // in mode switcher tab
    expect(find.text('สมัครสมาชิกใหม่'), findsOneWidget);

    // Verify Google button
    expect(find.text('ดำเนินการต่อด้วย Google'), findsOneWidget);

    // Verify Email & Password labels
    expect(find.text('อีเมลของคุณ'), findsOneWidget);
    expect(find.text('รหัสผ่าน'), findsOneWidget);
    expect(find.text('ลืมรหัสผ่าน?'), findsOneWidget);

    // Verify Castle Door initial button text
    expect(find.text('เปิดประตูเข้าสู่ระบบ'), findsOneWidget);

    // Tap on Sign Up tab
    await tester.tap(find.text('สมัครสมาชิกใหม่'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verify Door button changes text to Sign Up
    expect(find.text('เปิดประตูสร้างบัญชีใหม่'), findsOneWidget);
  });
}
