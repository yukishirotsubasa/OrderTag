import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:order_tag/data/database.dart';
import 'package:order_tag/data/image_store.dart';
import 'package:order_tag/data/providers.dart';
import 'package:order_tag/features/main_screen/image_canvas.dart';
import 'package:order_tag/widgets/sticker.dart';

// 1x1 transparent PNG.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

void main() {
  late AppDatabase db;
  late Directory dir;
  late RecordImage image;

  final taps = <Offset>[];
  final iconTaps = <PlacedIcon>[];
  final drags = <(PlacedIcon, Offset)>[];

  setUp(() async {
    taps.clear();
    iconTaps.clear();
    drags.clear();
    db = AppDatabase(
      DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
    );
    dir = Directory.systemTemp.createTempSync('order_tag_canvas');
    File('${dir.path}/x.png').writeAsBytesSync(_png);
    final rec = await db.createRecord('r', const [StoredImage('x.png', 400, 800)]);
    image = (await db.watchRecordImages(rec).first).first;
    final style = (await db.watchIconStyles().first).first;
    await db.placeIcon(image.id, style.id, 0.5, 0.5); // centre of a 400x800 canvas
  });

  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> pumpCanvas(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          imageStoreProvider.overrideWithValue(ImageStore(dir)),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: ImageCanvas(
              image: image,
              movingIconId: null,
              onTapImage: taps.add,
              onTapIcon: iconTaps.add,
              onIconDragged: (icon, p) => drags.add((icon, p)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await db.close();
  }

  Offset iconCenter(WidgetTester tester) => tester.getCenter(find.byType(IconSticker));

  testWidgets('tapping the icon reports an icon tap, not an image tap', (tester) async {
    await pumpCanvas(tester);
    await tester.tapAt(const Offset(200, 400));
    await tester.pump();
    expect(iconTaps, hasLength(1));
    expect(taps, isEmpty);
    await finish(tester);
  });

  testWidgets('tapping empty image reports normalized position', (tester) async {
    await pumpCanvas(tester);
    await tester.tapAt(const Offset(50, 100));
    await tester.pump();
    expect(taps, hasLength(1));
    expect(taps.single.dx, closeTo(0.125, 0.001));
    expect(taps.single.dy, closeTo(0.125, 0.001));
    expect(iconTaps, isEmpty);
    await finish(tester);
  });

  testWidgets('one-finger drag on an icon moves the icon only', (tester) async {
    await pumpCanvas(tester);
    final g = await tester.startGesture(const Offset(200, 400));
    for (var i = 0; i < 10; i++) {
      await g.moveBy(const Offset(0, 10));
    }
    await tester.pump();
    // Icon follows the finger exactly (no touch-slop lag).
    expect(iconCenter(tester).dy, closeTo(500, 0.5));
    await g.up();
    await tester.pump();

    expect(drags, hasLength(1));
    expect(drags.single.$2.dx, closeTo(0.5, 0.001));
    expect(drags.single.$2.dy, closeTo(0.625, 0.001));
    expect(iconTaps, isEmpty);
    expect(taps, isEmpty);
    await finish(tester);
  });

  testWidgets('pinch zoom works when one finger touches an icon (either order)', (tester) async {
    for (final iconFirst in [true, false]) {
      await pumpCanvas(tester);
      drags.clear();

      final onIcon = const Offset(200, 400);
      final other = const Offset(300, 500);
      final first = await tester.startGesture(iconFirst ? onIcon : other, pointer: 1);
      final second = await tester.startGesture(iconFirst ? other : onIcon, pointer: 2);
      // Spread the fingers in small steps: distance doubles around the same
      // focal point (250, 450).
      for (var i = 1; i <= 10; i++) {
        final d = Offset(5.0 * i, 5.0 * i);
        await first.moveTo((iconFirst ? onIcon : other) + (iconFirst ? -d : d));
        await second.moveTo((iconFirst ? other : onIcon) + (iconFirst ? d : -d));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await first.up();
      await second.up();
      await tester.pump();

      expect(drags, isEmpty, reason: 'icon must not be dragged (iconFirst=$iconFirst)');
      expect(iconTaps, isEmpty);
      // Scale 2 about the focal point (250,450): icon (200,400) -> (150,350).
      expect(iconCenter(tester).dx, closeTo(150, 10), reason: 'iconFirst=$iconFirst');
      expect(iconCenter(tester).dy, closeTo(350, 10), reason: 'iconFirst=$iconFirst');

      await tester.pumpWidget(const SizedBox());
    }
    await db.close();
  });
}
