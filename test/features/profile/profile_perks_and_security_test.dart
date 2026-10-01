import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/features/profile/presentation/widgets/perks/barn_door_accordion.dart';
import 'package:master_activity_app/features/profile/presentation/widgets/security/security_account_panel.dart';
import 'package:master_activity_app/features/profile/presentation/widgets/shared/coming_soon_dialog.dart';

void main() {
  testWidgets('BarnDoorAccordion expands and reveals perks and boba tea price tag',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: BarnDoorAccordion(),
          ),
        ),
      ),
    );

    expect(find.text('ปลดล็อกฟีเจอร์ทั้งหมด'), findsOneWidget);
    expect(find.text('เริ่มต้นเพียง 49 บาท/เดือน'), findsOneWidget);

    // แตะเพื่อกาง Accordion
    await tester.tap(find.text('ปลดล็อกฟีเจอร์ทั้งหมด'));
    await tester.pumpAndSettle();

    expect(find.text('ธีมและพาเลทสี'), findsOneWidget);
    expect(find.text('เพิ่มจำนวนของตกแต่งปฏิทิน'), findsOneWidget);
    expect(find.text('ราคาเท่าชานมไข่มุกแค่ 1 แก้ว'), findsOneWidget);
  });

  testWidgets('SecurityAccountPanel renders reset password, sign out and footer',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SecurityAccountPanel(),
            ),
          ),
        ),
      ),
    );

    expect(find.text('รีเซ็ตรหัสผ่าน'), findsOneWidget);
    expect(find.text('ออกจากระบบ'), findsOneWidget);
    expect(find.text('Master Activity • v1.0.0'), findsOneWidget);
  });

  testWidgets('ComingSoonDialog displays proper text and dismiss button',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ComingSoonDialog(
            title: 'ฟีเจอร์ใหม่',
            message: 'กำลังพัฒนาอยู่ครับ',
          ),
        ),
      ),
    );

    expect(find.text('ฟีเจอร์ใหม่'), findsOneWidget);
    expect(find.text('กำลังพัฒนาอยู่ครับ'), findsOneWidget);
    expect(find.text('เข้าใจแล้ว'), findsOneWidget);

    await tester.tap(find.text('เข้าใจแล้ว'));
    await tester.pump();
  });
}
