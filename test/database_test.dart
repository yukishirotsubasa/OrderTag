import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:order_tag/data/database.dart';
import 'package:order_tag/data/image_import.dart';
import 'package:order_tag/data/providers.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> recordWithImage() =>
      db.createRecord('r', [const StoredImage('a.jpg', 100, 200)]);

  Future<int> firstImageId(int recordId) async =>
      (await db.watchRecordImages(recordId).first).first.id;

  test('seeds settings and the four built-in styles into recent', () async {
    final settings = await db.watchSettings().first;
    expect(settings.globalScale, 1.0);
    expect(settings.recentCount, 5);

    final styles = await db.watchIconStyles().first;
    expect(styles.map((s) => s.content), containsAll(['✓', '1', '2', '3']));
    expect(styles.any((s) => s.pinned), isFalse);

    final shortcuts = computeShortcuts(styles, 5);
    expect(shortcuts.pinned, isEmpty);
    expect(shortcuts.recent.first.content, '✓');
  });

  test('shortcuts: pinned by pinOrder, recent excludes pinned and hidden, limited', () async {
    final styles = await db.watchIconStyles().first;
    final one = styles.firstWhere((s) => s.content == '1');
    final two = styles.firstWhere((s) => s.content == '2');
    final three = styles.firstWhere((s) => s.content == '3');
    await db.setPinned(two.id, true);
    await db.setPinned(one.id, true);
    await db.updateStyle(three.id, const IconStylesCompanion(hidden: Value(true)));

    final s = computeShortcuts(await db.watchIconStyles().first, 1);
    expect(s.pinned.map((e) => e.content), ['2', '1']);
    expect(s.recent.map((e) => e.content), ['✓']);
  });

  test('removing a used style hides it; deleting its last use cleans it up', () async {
    final rec = await recordWithImage();
    final img = await firstImageId(rec);
    final style = (await db.watchIconStyles().first).first;
    await db.placeIcon(img, style.id, 0.5, 0.5);

    await db.removeStyle(style.id);
    var after = (await db.watchIconStyles().first).firstWhere((s) => s.id == style.id);
    expect(after.hidden, isTrue);

    await db.restoreStyle(style.id);
    after = (await db.watchIconStyles().first).firstWhere((s) => s.id == style.id);
    expect(after.hidden, isFalse);

    await db.removeStyle(style.id);
    final placed = (await db.placedIconsOf(img)).single;
    await db.deletePlacedIcon(placed.id);
    final ids = (await db.watchIconStyles().first).map((s) => s.id);
    expect(ids, isNot(contains(style.id)));
  });

  test('removing an unused style deletes it immediately', () async {
    final style = (await db.watchIconStyles().first).first;
    await db.removeStyle(style.id);
    final ids = (await db.watchIconStyles().first).map((s) => s.id);
    expect(ids, isNot(contains(style.id)));
  });

  test('deleteStyleEverywhere removes placed icons in every record', () async {
    final style = (await db.watchIconStyles().first).first;
    final a = await firstImageId(await recordWithImage());
    final b = await firstImageId(await recordWithImage());
    await db.placeIcon(a, style.id, 0.1, 0.1);
    await db.placeIcon(b, style.id, 0.2, 0.2);
    expect(await db.styleUsage(style.id), 2);

    await db.deleteStyleEverywhere(style.id);
    expect(await db.placedIconsOf(a), isEmpty);
    expect(await db.placedIconsOf(b), isEmpty);
  });

  test('deleting a record cascades images and icons and returns files', () async {
    final rec = await recordWithImage();
    final img = await firstImageId(rec);
    final style = (await db.watchIconStyles().first).first;
    await db.placeIcon(img, style.id, 0.3, 0.3);

    final files = await db.deleteRecord(rec);
    expect(files, ['a.jpg']);
    expect(await db.placedIconsOf(img), isEmpty);
    expect(await db.mostRecentlyOpenedRecordId(), isNull);
  });

  test('saveRestaurant applies order, removals and new images', () async {
    final id = await db.createRestaurant('店', const [
      StoredImage('x.jpg', 1, 1),
      StoredImage('y.jpg', 1, 1),
    ]);
    final before = await db.restaurantImagesOf(id);
    final x = before.firstWhere((e) => e.fileName == 'x.jpg');

    final removed = await db.saveRestaurant(id, '新店', [
      const StoredImage('z.jpg', 1, 1),
      x.id,
    ]);
    expect(removed, ['y.jpg']);
    expect((await db.getRestaurant(id)).name, '新店');
    expect((await db.restaurantImagesOf(id)).map((e) => e.fileName), ['z.jpg', 'x.jpg']);
  });

  test('record names', () {
    final t = DateTime(2026, 11, 6, 9, 5);
    expect(timeRecordName(t), '2026-11-06 09:05');
    expect(restaurantRecordName('好味便當', t), '好味便當 2026/11/06');
  });
}
