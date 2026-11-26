import 'package:drift/drift.dart';

part 'database.g.dart';

enum IconType { text, emoji, image }

class OrderRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get lastOpenedAt => dateTime()();
}

class RecordImages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get recordId =>
      integer().references(OrderRecords, #id, onDelete: KeyAction.cascade)();

  /// File name inside the app image directory (not an absolute path).
  TextColumn get fileName => text()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  IntColumn get sortOrder => integer()();
}

class IconStyles extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get type => intEnum<IconType>()();

  /// Text / emoji content, or the image file name for [IconType.image].
  TextColumn get content => text()();

  /// Replaces the global scale when set (0.5–2.0).
  RealColumn get sizeOverride => real().nullable()();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  IntColumn get pinOrder => integer().withDefault(const Constant(0))();
  BoolColumn get hidden => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastUsedAt => dateTime().nullable()();
}

class PlacedIcons extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get imageId =>
      integer().references(RecordImages, #id, onDelete: KeyAction.cascade)();
  IntColumn get styleId =>
      integer().references(IconStyles, #id, onDelete: KeyAction.cascade)();

  /// Normalized centre position on the image (0..1).
  RealColumn get x => real()();
  RealColumn get y => real()();
}

class Restaurants extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer()();
}

class RestaurantImages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get restaurantId =>
      integer().references(Restaurants, #id, onDelete: KeyAction.cascade)();
  TextColumn get fileName => text()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  IntColumn get sortOrder => integer()();
}

class AppSettings extends Table {
  IntColumn get id => integer()();
  RealColumn get globalScale => real().withDefault(const Constant(1.0))();
  IntColumn get recentCount => integer().withDefault(const Constant(5))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Image data used when inserting images into a record or restaurant.
class StoredImage {
  const StoredImage(this.fileName, this.width, this.height);
  final String fileName;
  final int width;
  final int height;
}

class RecordSummary {
  RecordSummary(this.record, this.imageCount, this.iconCount, this.thumbFile);
  final OrderRecord record;
  final int imageCount;
  final int iconCount;
  final String? thumbFile;
}

class RestaurantSummary {
  RestaurantSummary(this.restaurant, this.imageCount, this.thumbFile);
  final Restaurant restaurant;
  final int imageCount;
  final String? thumbFile;
}

@DriftDatabase(
  tables: [
    OrderRecords,
    RecordImages,
    IconStyles,
    PlacedIcons,
    Restaurants,
    RestaurantImages,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(appSettings).insert(AppSettingsCompanion.insert(id: const Value(1)));
      // Built-in styles go to "recent" (not pinned); ✓ is the most recent.
      final now = DateTime.now();
      const defaults = ['✓', '1', '2', '3'];
      for (var i = 0; i < defaults.length; i++) {
        await into(iconStyles).insert(
          IconStylesCompanion.insert(
            type: IconType.text,
            content: defaults[i],
            lastUsedAt: Value(now.subtract(Duration(seconds: i))),
          ),
        );
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  // ---------------------------------------------------------------- settings

  Stream<AppSetting> watchSettings() =>
      (select(appSettings)..where((t) => t.id.equals(1))).watchSingle();

  Future<void> updateSettings({double? globalScale, int? recentCount}) =>
      (update(appSettings)..where((t) => t.id.equals(1))).write(
        AppSettingsCompanion(
          globalScale: globalScale == null ? const Value.absent() : Value(globalScale),
          recentCount: recentCount == null ? const Value.absent() : Value(recentCount),
        ),
      );

  // ----------------------------------------------------------------- records

  Future<int?> mostRecentlyOpenedRecordId({int? excluding}) async {
    final q = select(orderRecords)
      ..orderBy([(t) => OrderingTerm.desc(t.lastOpenedAt)])
      ..limit(1);
    if (excluding != null) q.where((t) => t.id.equals(excluding).not());
    return (await q.getSingleOrNull())?.id;
  }

  Stream<OrderRecord?> watchRecord(int id) =>
      (select(orderRecords)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Stream<List<RecordSummary>> watchRecordSummaries() {
    return customSelect(
      'SELECT r.*, '
      '(SELECT COUNT(*) FROM record_images i WHERE i.record_id = r.id) AS image_count, '
      '(SELECT COUNT(*) FROM placed_icons p JOIN record_images i ON p.image_id = i.id '
      'WHERE i.record_id = r.id) AS icon_count, '
      '(SELECT file_name FROM record_images i WHERE i.record_id = r.id '
      'ORDER BY sort_order LIMIT 1) AS thumb '
      'FROM order_records r ORDER BY r.created_at DESC',
      readsFrom: {orderRecords, recordImages, placedIcons},
    ).watch().map(
      (rows) => [
        for (final row in rows)
          RecordSummary(
            orderRecords.map(row.data),
            row.read<int>('image_count'),
            row.read<int>('icon_count'),
            row.readNullable<String>('thumb'),
          ),
      ],
    );
  }

  Future<int> createRecord(String name, List<StoredImage> images) {
    return transaction(() async {
      final now = DateTime.now();
      final id = await into(orderRecords).insert(
        OrderRecordsCompanion.insert(name: name, createdAt: now, lastOpenedAt: now),
      );
      await addRecordImages(id, images);
      return id;
    });
  }

  Future<void> touchRecord(int id) =>
      (update(orderRecords)..where((t) => t.id.equals(id))).write(
        OrderRecordsCompanion(lastOpenedAt: Value(DateTime.now())),
      );

  Future<void> renameRecord(int id, String name) =>
      (update(orderRecords)..where((t) => t.id.equals(id))).write(
        OrderRecordsCompanion(name: Value(name)),
      );

  /// Deletes the record and returns the file names that are no longer used.
  Future<List<String>> deleteRecord(int id) {
    return transaction(() async {
      final files = await (select(recordImages)..where((t) => t.recordId.equals(id)))
          .map((r) => r.fileName)
          .get();
      await (delete(orderRecords)..where((t) => t.id.equals(id))).go();
      return [...files, ...await cleanupHiddenStyles()];
    });
  }

  // ------------------------------------------------------------ record images

  Stream<List<RecordImage>> watchRecordImages(int recordId) =>
      (select(recordImages)
            ..where((t) => t.recordId.equals(recordId))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .watch();

  Future<void> addRecordImages(int recordId, List<StoredImage> images) async {
    final maxOrder = recordImages.sortOrder.max();
    final current = await (selectOnly(recordImages)
          ..addColumns([maxOrder])
          ..where(recordImages.recordId.equals(recordId)))
        .map((r) => r.read(maxOrder))
        .getSingle();
    var order = (current ?? -1) + 1;
    await batch((b) {
      for (final img in images) {
        b.insert(
          recordImages,
          RecordImagesCompanion.insert(
            recordId: recordId,
            fileName: img.fileName,
            width: img.width,
            height: img.height,
            sortOrder: order++,
          ),
        );
      }
    });
  }

  /// Deletes one image (and its icons); returns unused file names.
  Future<List<String>> deleteRecordImage(int imageId) {
    return transaction(() async {
      final img = await (select(recordImages)..where((t) => t.id.equals(imageId)))
          .getSingle();
      await (delete(recordImages)..where((t) => t.id.equals(imageId))).go();
      return [img.fileName, ...await cleanupHiddenStyles()];
    });
  }

  Future<void> reorderRecordImages(List<int> orderedIds) => batch((b) {
    for (var i = 0; i < orderedIds.length; i++) {
      b.update(
        recordImages,
        RecordImagesCompanion(sortOrder: Value(i)),
        where: (t) => t.id.equals(orderedIds[i]),
      );
    }
  });

  // ------------------------------------------------------------ placed icons

  Stream<List<PlacedIcon>> watchPlacedIcons(int imageId) =>
      (select(placedIcons)..where((t) => t.imageId.equals(imageId))).watch();

  Future<List<PlacedIcon>> placedIconsOf(int imageId) =>
      (select(placedIcons)..where((t) => t.imageId.equals(imageId))).get();

  Future<void> placeIcon(int imageId, int styleId, double x, double y) {
    return transaction(() async {
      await into(placedIcons).insert(
        PlacedIconsCompanion.insert(imageId: imageId, styleId: styleId, x: x, y: y),
      );
      await markStyleUsed(styleId);
    });
  }

  Future<void> movePlacedIcon(int id, double x, double y) =>
      (update(placedIcons)..where((t) => t.id.equals(id))).write(
        PlacedIconsCompanion(x: Value(x), y: Value(y)),
      );

  Future<List<String>> deletePlacedIcon(int id) {
    return transaction(() async {
      await (delete(placedIcons)..where((t) => t.id.equals(id))).go();
      return cleanupHiddenStyles();
    });
  }

  // ------------------------------------------------------------- icon styles

  Stream<List<IconStyle>> watchIconStyles() => select(iconStyles).watch();

  Stream<Map<int, int>> watchStyleUsage() {
    final count = placedIcons.id.count();
    return (selectOnly(placedIcons)
          ..addColumns([placedIcons.styleId, count])
          ..groupBy([placedIcons.styleId]))
        .watch()
        .map((rows) => {for (final r in rows) r.read(placedIcons.styleId)!: r.read(count)!});
  }

  Future<int> styleUsage(int styleId) async {
    final count = placedIcons.id.count();
    return (selectOnly(placedIcons)
          ..addColumns([count])
          ..where(placedIcons.styleId.equals(styleId)))
        .map((r) => r.read(count)!)
        .getSingle();
  }

  Future<void> markStyleUsed(int styleId) =>
      (update(iconStyles)..where((t) => t.id.equals(styleId))).write(
        IconStylesCompanion(lastUsedAt: Value(DateTime.now())),
      );

  Future<int> nextPinOrder() async {
    final maxOrder = iconStyles.pinOrder.max();
    final v = await (selectOnly(iconStyles)
          ..addColumns([maxOrder])
          ..where(iconStyles.pinned.equals(true)))
        .map((r) => r.read(maxOrder))
        .getSingle();
    return (v ?? -1) + 1;
  }

  Future<int> insertStyle(IconStylesCompanion style) => into(iconStyles).insert(style);

  Future<void> updateStyle(int id, IconStylesCompanion style) =>
      (update(iconStyles)..where((t) => t.id.equals(id))).write(style);

  Future<void> setPinned(int id, bool pinned) async {
    await updateStyle(
      id,
      IconStylesCompanion(
        pinned: Value(pinned),
        pinOrder: Value(pinned ? await nextPinOrder() : 0),
      ),
    );
  }

  Future<void> reorderPinned(List<int> orderedIds) => batch((b) {
    for (var i = 0; i < orderedIds.length; i++) {
      b.update(
        iconStyles,
        IconStylesCompanion(pinOrder: Value(i)),
        where: (t) => t.id.equals(orderedIds[i]),
      );
    }
  });

  /// Removes a style from the library. Used styles become hidden (history);
  /// unused ones are deleted. Returns the file names that are no longer used.
  Future<List<String>> removeStyle(int id) {
    return transaction(() async {
      if (await styleUsage(id) > 0) {
        await updateStyle(
          id,
          const IconStylesCompanion(hidden: Value(true), pinned: Value(false)),
        );
        return const [];
      }
      return _deleteStyleRow(id);
    });
  }

  Future<void> restoreStyle(int id) =>
      updateStyle(id, const IconStylesCompanion(hidden: Value(false)));

  /// Deletes a style and every placed icon that uses it.
  Future<List<String>> deleteStyleEverywhere(int id) =>
      transaction(() => _deleteStyleRow(id));

  Future<List<String>> _deleteStyleRow(int id) async {
    final style = await (select(iconStyles)..where((t) => t.id.equals(id))).getSingle();
    await (delete(iconStyles)..where((t) => t.id.equals(id))).go();
    return style.type == IconType.image ? [style.content] : const [];
  }

  /// Hidden styles with no remaining usage are deleted automatically.
  Future<List<String>> cleanupHiddenStyles() async {
    final hidden = await (select(iconStyles)..where((t) => t.hidden.equals(true))).get();
    final removed = <String>[];
    for (final s in hidden) {
      if (await styleUsage(s.id) == 0) removed.addAll(await _deleteStyleRow(s.id));
    }
    return removed;
  }

  // ------------------------------------------------------------- restaurants

  Stream<List<RestaurantSummary>> watchRestaurantSummaries() {
    return customSelect(
      'SELECT r.*, '
      '(SELECT COUNT(*) FROM restaurant_images i WHERE i.restaurant_id = r.id) AS image_count, '
      '(SELECT file_name FROM restaurant_images i WHERE i.restaurant_id = r.id '
      'ORDER BY sort_order LIMIT 1) AS thumb '
      'FROM restaurants r ORDER BY r.sort_order',
      readsFrom: {restaurants, restaurantImages},
    ).watch().map(
      (rows) => [
        for (final row in rows)
          RestaurantSummary(
            restaurants.map(row.data),
            row.read<int>('image_count'),
            row.readNullable<String>('thumb'),
          ),
      ],
    );
  }

  Future<Restaurant> getRestaurant(int id) =>
      (select(restaurants)..where((t) => t.id.equals(id))).getSingle();

  Future<List<RestaurantImage>> restaurantImagesOf(int restaurantId) =>
      (select(restaurantImages)
            ..where((t) => t.restaurantId.equals(restaurantId))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get();

  Future<int> createRestaurant(String name, List<StoredImage> images) {
    return transaction(() async {
      final maxOrder = restaurants.sortOrder.max();
      final current = await (selectOnly(restaurants)..addColumns([maxOrder]))
          .map((r) => r.read(maxOrder))
          .getSingle();
      final id = await into(restaurants).insert(
        RestaurantsCompanion.insert(name: name, sortOrder: (current ?? -1) + 1),
      );
      await _insertRestaurantImages(id, images, 0);
      return id;
    });
  }

  Future<void> _insertRestaurantImages(int restaurantId, List<StoredImage> images, int start) =>
      batch((b) {
        var order = start;
        for (final img in images) {
          b.insert(
            restaurantImages,
            RestaurantImagesCompanion.insert(
              restaurantId: restaurantId,
              fileName: img.fileName,
              width: img.width,
              height: img.height,
              sortOrder: order++,
            ),
          );
        }
      });

  /// Replaces the restaurant's name and image list in one save.
  /// [order] is the final display order; each entry is either an existing
  /// image id (int) or a new [StoredImage]. Existing images missing from
  /// [order] are deleted. Returns the file names of removed images.
  Future<List<String>> saveRestaurant(int id, String name, List<Object> order) {
    return transaction(() async {
      await (update(restaurants)..where((t) => t.id.equals(id))).write(
        RestaurantsCompanion(name: Value(name)),
      );
      final existing = await restaurantImagesOf(id);
      final keptIds = order.whereType<int>().toSet();
      final removed = existing.where((e) => !keptIds.contains(e.id)).toList();
      if (removed.isNotEmpty) {
        await (delete(restaurantImages)..where((t) => t.id.isIn(removed.map((e) => e.id))))
            .go();
      }
      for (var i = 0; i < order.length; i++) {
        final item = order[i];
        if (item is int) {
          await (update(restaurantImages)..where((t) => t.id.equals(item))).write(
            RestaurantImagesCompanion(sortOrder: Value(i)),
          );
        } else if (item is StoredImage) {
          await _insertRestaurantImages(id, [item], i);
        }
      }
      return removed.map((e) => e.fileName).toList();
    });
  }

  Future<void> reorderRestaurants(List<int> orderedIds) => batch((b) {
    for (var i = 0; i < orderedIds.length; i++) {
      b.update(
        restaurants,
        RestaurantsCompanion(sortOrder: Value(i)),
        where: (t) => t.id.equals(orderedIds[i]),
      );
    }
  });

  Future<List<String>> deleteRestaurant(int id) {
    return transaction(() async {
      final files = (await restaurantImagesOf(id)).map((e) => e.fileName).toList();
      await (delete(restaurants)..where((t) => t.id.equals(id))).go();
      return files;
    });
  }
}
