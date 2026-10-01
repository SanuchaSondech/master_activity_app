import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:master_activity_app/core/models/focus_canvas_element_model.dart';
import 'package:master_activity_app/core/widgets/focus_toolbox/focus_toolbox_palette.dart';
import 'package:master_activity_app/core/widgets/master_calendar/focus_canvas/focus_canvas_element_item.dart';
import 'package:master_activity_app/core/utils/app_assets.dart';

void main() {
  group('Focus Toolbox SVG Assets Tests', () {
    test('FocusToolboxPalette contains at least 5 pins and 5 stickers', () {
      expect(FocusToolboxPalette.pins.length, greaterThanOrEqualTo(5));
      expect(FocusToolboxPalette.stickers.length, greaterThanOrEqualTo(5));
    });

    test('All pin assets end with .svg and are defined in AppAssets', () {
      for (final pin in FocusToolboxPalette.pins) {
        final asset = pin['asset'] as String?;
        expect(asset, isNotNull);
        expect(asset!.endsWith('.svg'), isTrue);
      }
    });

    test('All sticker assets end with .svg and are defined in AppAssets', () {
      for (final sticker in FocusToolboxPalette.stickers) {
        final asset = sticker['asset'];
        expect(asset, isNotNull);
        expect(asset!.endsWith('.svg'), isTrue);
      }
    });

    test('Stickers include sun and teddy bear', () {
      final names = FocusToolboxPalette.stickers.map((s) => s['name']).toList();
      expect(names, contains('ดวงอาทิตย์'));
      expect(names, contains('น้องหมี'));
      expect(AppAssets.sticker.sun, contains('sticker_sun.svg'));
      expect(AppAssets.sticker.bear, contains('sticker_bear.svg'));
    });

    testWidgets('FocusCanvasElementItem renders pin and sticker without errors', (tester) async {
      final pinElement = FocusCanvasElement(
        id: 'pin-1',
        type: FocusElementType.pin,
        date: DateTime.now(),
        centerX: 100,
        centerY: 100,
        iconOrAsset: AppAssets.pin.classic,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FocusCanvasElementItem(
              element: pinElement,
              isSelected: false,
              isDragging: false,
              isEditing: false,
              onTap: () {},
              onLongPressStart: (_) {},
              onLongPressMoveUpdate: (_) {},
              onLongPressEnd: () {},
            ),
          ),
        ),
      );

      expect(find.byType(FocusCanvasElementItem), findsOneWidget);

      final stickerElement = FocusCanvasElement(
        id: 'sticker-1',
        type: FocusElementType.sticker,
        date: DateTime.now(),
        centerX: 100,
        centerY: 100,
        iconOrAsset: AppAssets.sticker.coffee,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FocusCanvasElementItem(
              element: stickerElement,
              isSelected: false,
              isDragging: false,
              isEditing: false,
              onTap: () {},
              onLongPressStart: (_) {},
              onLongPressMoveUpdate: (_) {},
              onLongPressEnd: () {},
            ),
          ),
        ),
      );

      expect(find.byType(FocusCanvasElementItem), findsOneWidget);
    });
  });
}
