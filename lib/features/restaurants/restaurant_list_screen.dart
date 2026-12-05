import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../widgets/haptics.dart';
import '../../widgets/thumbnail.dart';
import '../navigation.dart';
import 'restaurant_edit_screen.dart';

class RestaurantListScreen extends ConsumerStatefulWidget {
  const RestaurantListScreen({super.key});

  @override
  ConsumerState<RestaurantListScreen> createState() => _RestaurantListScreenState();
}

class _RestaurantListScreenState extends ConsumerState<RestaurantListScreen> {
  /// Local copy so a drag-reorder shows immediately before the DB stream updates.
  List<RestaurantSummary>? _optimistic;

  @override
  Widget build(BuildContext context) {
    final fromDb = ref.watch(restaurantSummariesProvider).valueOrNull ?? const <RestaurantSummary>[];
    final items = _optimistic ?? fromDb;

    return Scaffold(
      appBar: AppBar(title: const Text('常用餐廳')),
      drawer: const AppDrawer(),
      body: ReorderableListView.builder(
        itemCount: items.length,
        onReorderStart: (_) => Haptics.tick(),
        onReorderEnd: (_) => Haptics.tap(),
        onReorder: (oldIndex, newIndex) async {
          final list = [...items];
          if (newIndex > oldIndex) newIndex -= 1;
          list.insert(newIndex, list.removeAt(oldIndex));
          setState(() => _optimistic = list);
          await ref.read(databaseProvider).reorderRestaurants([for (final r in list) r.restaurant.id]);
          if (mounted) setState(() => _optimistic = null);
        },
        itemBuilder: (context, i) {
          final r = items[i];
          return ListTile(
            key: ValueKey(r.restaurant.id),
            leading: Thumbnail(fileName: r.thumbFile),
            title: Text(r.restaurant.name),
            subtitle: Text('${r.imageCount} 張圖'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => RestaurantEditScreen(restaurantId: r.restaurant.id),
              ),
            ),
          );
        },
      ),
    );
  }
}
