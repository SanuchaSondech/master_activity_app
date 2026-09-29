import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/core/theme/base/app_theme_colors_extension.dart';
import 'package:master_activity_app/core/theme/builtin/basic_light_colors.dart';
import 'package:master_activity_app/core/widgets/focus_toolbox/animated_trash_bin_icon.dart';
import 'package:master_activity_app/core/widgets/motion/motion.dart';

Widget buildTestApp({required Widget child}) {
  return MaterialApp(
    theme: ThemeData(
      extensions: const [
        AppThemeColorsExtension(BasicLightColors()),
      ],
    ),
    home: Scaffold(
      body: Center(
        child: child,
      ),
    ),
  );
}

void main() {
  group('CozyDelightButton Tests', () {
    testWidgets('renders label and icon correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: CozyDelightButton(
            label: 'Done',
            icon: Icons.check_circle_outline_rounded,
            onAction: () async {},
          ),
        ),
      );

      expect(find.text('Done'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline_rounded), findsOneWidget);
    });

    testWidgets('triggers onAction callback after animation tap', (WidgetTester tester) async {
      bool actionCalled = false;

      await tester.pumpWidget(
        buildTestApp(
          child: CozyDelightButton(
            label: 'Done',
            icon: Icons.check_circle_outline_rounded,
            onAction: () async {
              actionCalled = true;
            },
          ),
        ),
      );

      await tester.tap(find.byType(CozyDelightButton));
      await tester.pump();
      // Pump frames to complete the 320ms controller animation
      await tester.pump(const Duration(milliseconds: 350));
      // Pump to trigger Future.delayed(100ms)
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump();

      expect(actionCalled, isTrue);
    });
  });

  group('SparkleBurstPainter Tests', () {
    test('SparkleBurstPainter shouldRepaint returns correct values', () {
      final painter1 = SparkleBurstPainter(progress: 0.5, sparkleColor: Colors.amber);
      final painter2 = SparkleBurstPainter(progress: 0.5, sparkleColor: Colors.amber);
      final painter3 = SparkleBurstPainter(progress: 0.8, sparkleColor: Colors.amber);
      final painter4 = SparkleBurstPainter(progress: 0.5, sparkleColor: Colors.red);

      expect(painter1.shouldRepaint(painter2), isFalse);
      expect(painter1.shouldRepaint(painter3), isTrue);
      expect(painter1.shouldRepaint(painter4), isTrue);
    });
  });

  group('CozyMorphModalRoute Tests', () {
    testWidgets('opens modal smoothly from sourceRect and morphs in', (WidgetTester tester) async {
      const source = Rect.fromLTWH(50, 100, 80, 40);

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: const [
              AppThemeColorsExtension(BasicLightColors()),
            ],
          ),
          home: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    CozyMorphModalRoute<void>(
                      sourceRect: source,
                      targetHeight: 330.0,
                      builder: (ctx) => const SizedBox(
                        key: ValueKey('modal_content'),
                        width: 300,
                        height: 330,
                        child: Text('Modal Active'),
                      ),
                    ),
                  );
                },
                child: const Text('Open Modal'),
              );
            },
          ),
        ),
      );

      expect(find.text('Open Modal'), findsOneWidget);
      expect(find.byKey(const ValueKey('modal_content')), findsNothing);

      // Tap to open
      await tester.tap(find.text('Open Modal'));
      await tester.pump(); // Start transition
      await tester.pump(const Duration(milliseconds: 150)); // Midway animation

      expect(find.byKey(const ValueKey('modal_content')), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 200)); // Finish opening
      expect(find.text('Modal Active'), findsOneWidget);
    });
  });

  group('AnimatedTrashBinIcon & DustPuffPainter Tests', () {
    testWidgets('AnimatedTrashBinIcon renders and reacts to isHovered', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AnimatedTrashBinIcon(isHovered: false),
          ),
        ),
      );

      expect(find.byType(AnimatedTrashBinIcon), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AnimatedTrashBinIcon(isHovered: true),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(AnimatedTrashBinIcon), findsOneWidget);
    });

    test('DustPuffPainter shouldRepaint returns correct values', () {
      final p1 = DustPuffPainter(progress: 0.2);
      final p2 = DustPuffPainter(progress: 0.2);
      final p3 = DustPuffPainter(progress: 0.7);

      expect(p1.shouldRepaint(p2), isFalse);
      expect(p1.shouldRepaint(p3), isTrue);
    });
  });
}
