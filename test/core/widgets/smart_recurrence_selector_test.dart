import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/core/models/event_recurrence_rule.dart';
import 'package:master_activity_app/core/widgets/event_modal/smart_recurrence_selector.dart';

void main() {
  testWidgets('SmartRecurrenceSelector displays compact non-recurring pill by default',
      (WidgetTester tester) async {
    EventRecurrenceRule currentRule = EventRecurrenceRule.none();
    final baseDate = DateTime(2026, 10, 2);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SmartRecurrenceSelector(
              baseDate: baseDate,
              rule: currentRule,
              onChanged: (newRule) => currentRule = newRule,
            ),
          ),
        ),
      ),
    );

    expect(find.text('ครั้งเดียว'), findsOneWidget);
    expect(find.byIcon(Icons.repeat_rounded), findsOneWidget);
    expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsOneWidget);
  });

  testWidgets('SmartRecurrenceSelector displays smart label and end condition badge when recurring',
      (WidgetTester tester) async {
    final recurringRule = const EventRecurrenceRule(
      frequency: RecurrenceFrequency.weekly,
      endType: RecurrenceEndType.forever,
    );
    // 2026-10-02 is a Friday
    final baseDate = DateTime(2026, 10, 2);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SmartRecurrenceSelector(
              baseDate: baseDate,
              rule: recurringRule,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('ทุกสัปดาห์'), findsOneWidget);
    expect(find.text('ตลอดไป'), findsOneWidget);
    expect(find.byIcon(Icons.repeat_on_rounded), findsOneWidget);
  });

  testWidgets('SmartRecurrenceSelector does not overflow on narrow 360dp screen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final recurringRule = EventRecurrenceRule(
      frequency: RecurrenceFrequency.weekly,
      endType: RecurrenceEndType.untilDate,
      untilDate: DateTime(2026, 12, 31),
    );
    final baseDate = DateTime(2026, 10, 2);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: SmartRecurrenceSelector(
              baseDate: baseDate,
              rule: recurringRule,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
