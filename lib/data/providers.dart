import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database.dart';
import 'image_store.dart';

/// Overridden in `main()` (and in tests).
final databaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError());
final imageStoreProvider = Provider<ImageStore>((ref) => throw UnimplementedError());

/// Record opened at startup (most recently opened one). Overridden in `main()`.
final initialRecordIdProvider = Provider<int?>((ref) => null);

const double iconBaseHeight = 28;
const double minIconScale = 0.5;
const double maxIconScale = 2.0;

final settingsProvider = StreamProvider<AppSetting>(
  (ref) => ref.watch(databaseProvider).watchSettings(),
);

class CurrentRecordNotifier extends Notifier<int?> {
  @override
  int? build() => ref.watch(initialRecordIdProvider);

  Future<void> open(int? id) async {
    state = id;
    if (id != null) await ref.read(databaseProvider).touchRecord(id);
  }
}

final currentRecordIdProvider = NotifierProvider<CurrentRecordNotifier, int?>(
  CurrentRecordNotifier.new,
);

final recordProvider = StreamProvider.family<OrderRecord?, int>(
  (ref, id) => ref.watch(databaseProvider).watchRecord(id),
);

final recordImagesProvider = StreamProvider.family<List<RecordImage>, int>(
  (ref, recordId) => ref.watch(databaseProvider).watchRecordImages(recordId),
);

final placedIconsProvider = StreamProvider.family<List<PlacedIcon>, int>(
  (ref, imageId) => ref.watch(databaseProvider).watchPlacedIcons(imageId),
);

final recordSummariesProvider = StreamProvider<List<RecordSummary>>(
  (ref) => ref.watch(databaseProvider).watchRecordSummaries(),
);

final restaurantSummariesProvider = StreamProvider<List<RestaurantSummary>>(
  (ref) => ref.watch(databaseProvider).watchRestaurantSummaries(),
);

final iconStylesProvider = StreamProvider<List<IconStyle>>(
  (ref) => ref.watch(databaseProvider).watchIconStyles(),
);

final styleUsageProvider = StreamProvider<Map<int, int>>(
  (ref) => ref.watch(databaseProvider).watchStyleUsage(),
);

/// Pinned and recent styles for the shortcut bar.
class ShortcutStyles {
  const ShortcutStyles(this.pinned, this.recent);
  final List<IconStyle> pinned;
  final List<IconStyle> recent;
}

ShortcutStyles computeShortcuts(List<IconStyle> styles, int recentCount) {
  final visible = styles.where((s) => !s.hidden);
  final pinned = visible.where((s) => s.pinned).toList()
    ..sort((a, b) => a.pinOrder.compareTo(b.pinOrder));
  final recent = visible.where((s) => !s.pinned && s.lastUsedAt != null).toList()
    ..sort((a, b) => b.lastUsedAt!.compareTo(a.lastUsedAt!));
  return ShortcutStyles(pinned, recent.take(recentCount).toList());
}

final shortcutStylesProvider = Provider<ShortcutStyles>((ref) {
  final styles = ref.watch(iconStylesProvider).valueOrNull ?? const [];
  final count = ref.watch(settingsProvider).valueOrNull?.recentCount ?? 5;
  return computeShortcuts(styles, count);
});

/// Effective on-screen height of a style in logical pixels (dp).
double iconHeightFor(IconStyle style, AppSetting? settings) =>
    iconBaseHeight * (style.sizeOverride ?? settings?.globalScale ?? 1.0);
