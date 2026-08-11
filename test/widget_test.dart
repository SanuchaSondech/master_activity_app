import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:master_activity_app/app/app.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MasterActivityApp(),
      ),
    );

    expect(find.byType(MasterActivityApp), findsOneWidget);
  });
}
