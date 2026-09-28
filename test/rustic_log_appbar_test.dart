import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/features/calendar/presentation/widgets/rustic_log_appbar.dart';

void main() {
  group('RusticLogAppBar Tests', () {
    testWidgets('renders log beam, title, studio badge, cat, ivy, and profile button', (tester) async {
      bool profileTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: RusticLogAppBar(
              onProfileTap: () => profileTapped = true,
            ),
          ),
        ),
      );

      // Verify title is rendered and studio badge is removed
      expect(find.text('Master Activity'), findsOneWidget);
      expect(find.text('สตูดิโอ'), findsNothing);

      // Verify profile action button with tooltip
      final profileBtn = find.byTooltip('ข้อมูลผู้ใช้งาน');
      expect(profileBtn, findsOneWidget);

      // Tap profile button
      await tester.tap(profileBtn);
      await tester.pump();
      expect(profileTapped, isTrue);

      // Verify RusticLogAppBar preferred size is 64.0 (ชั้นวางปฏิทินไม่เลื่อนลง)
      final appBarFinder = find.byType(RusticLogAppBar);
      final RusticLogAppBar appBarWidget = tester.widget(appBarFinder);
      expect(appBarWidget.preferredSize.height, equals(64.0));
    });

    testWidgets('cat mascot and ivy branch handle tap micro-interactions', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            appBar: RusticLogAppBar(),
          ),
        ),
      );

      // Tap cat mascot to trigger purr
      final catBtn = find.byKey(const Key('cat_mascot_button'));
      expect(catBtn, findsOneWidget);
      await tester.tap(catBtn, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 100));

      // Tap ivy vine to trigger sway
      final ivyBtn = find.byKey(const Key('ivy_vine_button'));
      expect(ivyBtn, findsOneWidget);
      await tester.tap(ivyBtn, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 100));

      // Advance time for animations to complete smoothly
      await tester.pump(const Duration(seconds: 2));
    });
  });
}
