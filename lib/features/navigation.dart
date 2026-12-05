import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/image_import.dart';
import '../data/providers.dart';

enum AppPage { main, records, restaurants, icons, settings }

class PageNotifier extends Notifier<AppPage> {
  @override
  AppPage build() => AppPage.main;

  void go(AppPage page) => state = page;
}

final pageProvider = NotifierProvider<PageNotifier, AppPage>(PageNotifier.new);

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(pageProvider);

    void go(AppPage target) {
      Navigator.pop(context);
      ref.read(pageProvider.notifier).go(target);
    }

    Widget item(AppPage target, IconData icon, String label) => ListTile(
      leading: Icon(icon),
      title: Text(label),
      selected: page == target,
      onTap: () => go(target),
    );

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
              child: Text('點餐小幫手', style: Theme.of(context).textTheme.titleLarge),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              onPressed: () => startNewRecord(context, ref, fromDrawer: true),
              icon: const Icon(Icons.add),
              label: const Text('新增'),
            ),
            const SizedBox(height: 12),
            item(AppPage.records, Icons.receipt_long_outlined, '點餐紀錄'),
            item(AppPage.restaurants, Icons.storefront_outlined, '常用餐廳'),
            item(AppPage.icons, Icons.interests_outlined, '圖標庫'),
            item(AppPage.settings, Icons.settings_outlined, '設定'),
          ],
        ),
      ),
    );
  }
}

/// Result of the "new record" menu.
sealed class NewRecordChoice {}

class PickChoice extends NewRecordChoice {
  PickChoice(this.source);
  final PickSource source;
}

class RestaurantChoice extends NewRecordChoice {
  RestaurantChoice(this.restaurant);
  final Restaurant restaurant;
}

/// Shows the new-record menu and creates the record. When [fromDrawer] the
/// drawer is closed once a choice is made.
Future<void> startNewRecord(
  BuildContext context,
  WidgetRef ref, {
  bool fromDrawer = false,
}) async {
  // The drawer (and its WidgetRef) is disposed once it closes, which happens
  // before the picker returns. Use the app-wide container for everything
  // after that point, otherwise the new record is never opened.
  final container = ProviderScope.containerOf(context);
  final choice = await showDialog<NewRecordChoice>(
    context: context,
    builder: (_) => const _NewRecordDialog(),
  );
  if (choice == null || !context.mounted) return;
  final navigator = Navigator.of(context);
  if (fromDrawer) navigator.pop();

  final db = container.read(databaseProvider);
  final store = container.read(imageStoreProvider);
  final now = DateTime.now();
  int? id;
  switch (choice) {
    case PickChoice(:final source):
      final pickContext = navigator.context;
      if (!pickContext.mounted) return;
      final images = await pickMenuImages(pickContext, store, source);
      if (images.isEmpty) return;
      id = await db.createRecord(timeRecordName(now), images);
    case RestaurantChoice(:final restaurant):
      final source = await db.restaurantImagesOf(restaurant.id);
      final images = [
        for (final img in source)
          await store.duplicate(StoredImage(img.fileName, img.width, img.height)),
      ];
      id = await db.createRecord(restaurantRecordName(restaurant.name, now), images);
  }
  await container.read(currentRecordIdProvider.notifier).open(id);
  container.read(pageProvider.notifier).go(AppPage.main);
}

class _NewRecordDialog extends ConsumerStatefulWidget {
  const _NewRecordDialog();

  @override
  ConsumerState<_NewRecordDialog> createState() => _NewRecordDialogState();
}

class _NewRecordDialogState extends ConsumerState<_NewRecordDialog> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final restaurants = ref.watch(restaurantSummariesProvider).valueOrNull ?? const [];
    final hasRestaurants = restaurants.isNotEmpty;

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
              child: Text('新增點餐紀錄', style: theme.textTheme.labelLarge),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('拍照'),
              onTap: () => Navigator.pop(context, PickChoice(PickSource.camera)),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('相簿（可多選）'),
              onTap: () => Navigator.pop(context, PickChoice(PickSource.gallery)),
            ),
            ListTile(
              enabled: hasRestaurants,
              leading: const Icon(Icons.storefront_outlined),
              title: const Text('常用餐廳'),
            ),
            if (hasRestaurants)
              ConstrainedBox(
                // About five rows visible; scroll beyond that.
                constraints: const BoxConstraints(maxHeight: 5 * 48),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(left: 40, right: 12),
                  children: [
                    for (final r in restaurants)
                      _restaurantRow(theme, r.restaurant),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _restaurantRow(ThemeData theme, Restaurant r) {
    final selected = _selected == r.id;
    return Container(
      height: 44,
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: selected ? theme.colorScheme.primaryContainer : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => setState(() => _selected = r.id),
        child: Padding(
          padding: const EdgeInsets.only(left: 12, right: 6),
          child: Row(
            children: [
              Expanded(child: Text(r.name, overflow: TextOverflow.ellipsis)),
              if (selected)
                FilledButton(
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onPressed: () => Navigator.pop(context, RestaurantChoice(r)),
                  child: const Text('確認'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
