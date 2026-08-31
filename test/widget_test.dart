import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:master_activity_app/app/app.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: MasterActivityApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(MasterActivityApp), findsOneWidget);
  });
}
