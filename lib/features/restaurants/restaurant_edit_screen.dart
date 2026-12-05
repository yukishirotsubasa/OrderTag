import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/image_import.dart';
import '../../data/providers.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/haptics.dart';

class _EditImage {
  _EditImage(this.image, {this.id, this.isNew = false});

  final int? id;
  final StoredImage image;
  final bool isNew;
  bool removed = false;
}

/// Edits a restaurant; nothing is written until「儲存」is pressed.
class RestaurantEditScreen extends ConsumerStatefulWidget {
  const RestaurantEditScreen({super.key, required this.restaurantId});

  final int restaurantId;

  @override
  ConsumerState<RestaurantEditScreen> createState() => _RestaurantEditScreenState();
}

class _RestaurantEditScreenState extends ConsumerState<RestaurantEditScreen> {
  final _name = TextEditingController();
  String _savedName = '';
  List<int> _savedOrder = const [];
  List<_EditImage> _items = [];
  bool _loaded = false;

  AppDatabase get _db => ref.read(databaseProvider);

  @override
  void initState() {
    super.initState();
    _load();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final r = await _db.getRestaurant(widget.restaurantId);
    final images = await _db.restaurantImagesOf(widget.restaurantId);
    if (!mounted) return;
    setState(() {
      _savedName = r.name;
      _name.text = r.name;
      _items = [
        for (final img in images)
          _EditImage(StoredImage(img.fileName, img.width, img.height), id: img.id),
      ];
      _savedOrder = [for (final i in _items) i.id!];
      _loaded = true;
    });
  }

  bool get _dirty =>
      _loaded &&
      (_name.text.trim() != _savedName ||
          _items.any((i) => i.removed || i.isNew) ||
          !const ListEquality<int?>().equals([for (final i in _items) i.id], _savedOrder));

  Future<bool> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final name = _name.text.trim();
    if (name.isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('請輸入名稱')));
      return false;
    }
    final kept = _items.where((i) => !i.removed).toList();
    final order = <Object>[for (final i in kept) i.id ?? i.image];
    final removedFiles = await _db.saveRestaurant(widget.restaurantId, name, order);
    // New images that were added then removed again were never saved.
    final store = ref.read(imageStoreProvider);
    await store.deleteAll([
      ...removedFiles,
      for (final i in _items)
        if (i.isNew && i.removed) i.image.fileName,
    ]);
    await _load();
    Haptics.tap();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('已儲存')));
    return true;
  }

  Future<void> _discardNewFiles() => ref.read(imageStoreProvider).deleteAll([
    for (final i in _items)
      if (i.isNew) i.image.fileName,
  ]);

  Future<void> _onBack() async {
    final navigator = Navigator.of(context);
    final choice = await askUnsavedChanges(context);
    switch (choice) {
      case UnsavedChoice.discard:
        await _discardNewFiles();
        navigator.pop();
      case UnsavedChoice.save:
        if (await _save()) navigator.pop();
      case UnsavedChoice.keepEditing:
        break;
    }
  }

  Future<void> _addImages() async {
    final source = await askPickSource(context);
    if (source == null || !mounted) return;
    final images = await pickMenuImages(context, ref.read(imageStoreProvider), source);
    setState(() => _items.addAll([for (final img in images) _EditImage(img, isNew: true)]));
  }

  Future<void> _deleteRestaurant() async {
    final ok = await confirmDelete(
      context,
      title: '刪除「$_savedName」？',
      message: '餐廳的圖片會一併刪除，無法復原。',
    );
    if (!ok || !mounted) return;
    final navigator = Navigator.of(context);
    final files = await _db.deleteRestaurant(widget.restaurantId);
    await ref.read(imageStoreProvider).deleteAll(files);
    await _discardNewFiles();
    navigator.pop();
  }

  void _move(int from, int to) {
    if (from == to) return;
    Haptics.tap();
    setState(() => _items.insert(to, _items.removeAt(from)));
  }

  @override
  Widget build(BuildContext context) {
    final dirty = _dirty;
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('編輯餐廳'),
          actions: [
            if (dirty) TextButton(onPressed: _save, child: const Text('儲存')),
            IconButton(
              tooltip: '刪除餐廳',
              color: Theme.of(context).colorScheme.error,
              onPressed: _deleteRestaurant,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        body: !_loaded
            ? const SizedBox.shrink()
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: '名稱', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.75,
                    children: [
                      for (var i = 0; i < _items.length; i++) _tile(i),
                      _addTile(),
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  Widget _tile(int index) {
    final item = _items[index];
    final store = ref.watch(imageStoreProvider);
    final cs = Theme.of(context).colorScheme;
    // Whole menu visible (contain) so pages stay recognizable.
    final picture = ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: ColoredBox(
        color: cs.surfaceContainerHighest,
        child: Image.file(store.file(item.image.fileName), fit: BoxFit.contain, cacheWidth: 512),
      ),
    );

    final content = Stack(
      fit: StackFit.expand,
      children: [
        if (item.removed)
          Opacity(
            opacity: 0.35,
            child: ColorFiltered(
              colorFilter: const ColorFilter.matrix([
                0.2126, 0.7152, 0.0722, 0, 0, //
                0.2126, 0.7152, 0.0722, 0, 0,
                0.2126, 0.7152, 0.0722, 0, 0,
                0, 0, 0, 1, 0,
              ]),
              child: picture,
            ),
          )
        else
          picture,
        if (item.removed) const Center(child: Text('將移除')),
        Positioned(
          top: 4,
          right: 4,
          child: Material(
            shape: const CircleBorder(),
            color: item.removed ? cs.primary : cs.surface,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => setState(() => item.removed = !item.removed),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  item.removed ? Icons.add : Icons.close,
                  size: 18,
                  color: item.removed ? cs.onPrimary : cs.onSurface,
                ),
              ),
            ),
          ),
        ),
      ],
    );

    return DragTarget<int>(
      onWillAcceptWithDetails: (d) => d.data != index,
      onAcceptWithDetails: (d) => _move(d.data, index),
      builder: (context, candidates, _) => LongPressDraggable<int>(
        data: index,
        feedback: SizedBox(width: 120, height: 160, child: Opacity(opacity: 0.8, child: picture)),
        childWhenDragging: Opacity(opacity: 0.3, child: content),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(
              color: candidates.isNotEmpty ? cs.primary : Colors.transparent,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: content,
        ),
      ),
    );
  }

  Widget _addTile() {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: _addImages,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: cs.outline),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, color: cs.onSurfaceVariant),
            const SizedBox(height: 4),
            Text('拍照／相簿', style: TextStyle(color: cs.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
