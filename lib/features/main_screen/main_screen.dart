import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/image_import.dart';
import '../../data/providers.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/haptics.dart';
import '../../widgets/sticker.dart';
import '../export/exporter.dart';
import '../icons/icon_editor_screen.dart';
import '../navigation.dart';
import '../restaurants/restaurant_edit_screen.dart';
import 'image_canvas.dart';
import 'image_carousel.dart';
import 'shortcut_bar.dart';

enum _MenuAction { save, share, gallery, delete }

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int? _shownRecordId;
  int _index = 0;
  int? _placingStyleId;
  PlacedIcon? _moving;
  bool _confirmingDelete = false;
  bool _carouselOpen = false;
  int _carouselIndex = 0;
  PageController? _pageController;

  AppDatabase get _db => ref.read(databaseProvider);

  bool get _hasMode =>
      _carouselOpen || _placingStyleId != null || _moving != null || _confirmingDelete;

  void _clearModes() {
    _placingStyleId = null;
    _moving = null;
    _confirmingDelete = false;
    _closeCarousel();
  }

  void _closeCarousel() {
    _carouselOpen = false;
    _pageController?.dispose();
    _pageController = null;
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recordId = ref.watch(currentRecordIdProvider);
    if (recordId != _shownRecordId) {
      _shownRecordId = recordId;
      _index = 0;
      _clearModes();
    }
    if (recordId == null) return _buildNoRecord(context);

    final record = ref.watch(recordProvider(recordId)).valueOrNull;
    final images = ref.watch(recordImagesProvider(recordId)).valueOrNull ?? const <RecordImage>[];
    if (_index >= images.length) _index = images.isEmpty ? 0 : images.length - 1;
    final current = images.isEmpty ? null : images[_index];

    return PopScope(
      canPop: !_hasMode,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(_clearModes);
      },
      child: Scaffold(
        appBar: _moving != null ? _buildMoveAppBar(context) : _buildAppBar(context, record, images),
        drawer: const AppDrawer(),
        body: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: current == null
                        ? _NoImages(onPick: (source) => _addImages(recordId, source, images.length))
                        : ImageCanvas(
                            image: current,
                            movingIconId: _moving?.id,
                            onTapImage: (p) => _onTapImage(current, p),
                            onTapIcon: _onTapIcon,
                            onIconDragged: (icon, p) => _db.movePlacedIcon(icon.id, p.dx, p.dy),
                          ),
                  ),
                  if (_placingStyleId != null && !_carouselOpen)
                    const Positioned(left: 0, right: 0, bottom: 12, child: Center(child: _Hint())),
                  // Overlay (not in the Column) so the image area keeps its size.
                  if (_confirmingDelete && _moving != null)
                    Positioned(left: 0, right: 0, bottom: 0, child: _buildDeleteBar(context)),
                  if (_carouselOpen && _pageController != null)
                    Positioned.fill(
                      child: ImageCarousel(
                        images: images,
                        controller: _pageController!,
                        currentIndex: _carouselIndex,
                        onPageChanged: (i) {
                          Haptics.tick();
                          setState(() => _carouselIndex = i);
                        },
                        onConfirm: () => setState(() {
                          _index = _carouselIndex;
                          _closeCarousel();
                        }),
                        onAdd: () async {
                          final source = await askPickSource(context);
                          if (source != null) await _addImages(recordId, source, images.length);
                        },
                        onLongPress: (i) => _onCarouselLongPress(images, i),
                      ),
                    ),
                ],
              ),
            ),
            ShortcutBar(
              selectedStyleId: _placingStyleId,
              onSelect: (style) {
                Haptics.tick();
                setState(() {
                  _moving = null;
                  _confirmingDelete = false;
                  _placingStyleId = _placingStyleId == style.id ? null : style.id;
                });
              },
              onAdd: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const IconEditorScreen()),
              ),
            ),
            _buildBottomKeys(context, images),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ appbar

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    OrderRecord? record,
    List<RecordImage> images,
  ) {
    return AppBar(
      title: InkWell(
        onTap: record == null ? null : () => _rename(record),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(record?.name ?? '', overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 6),
            const Icon(Icons.edit_outlined, size: 16),
          ],
        ),
      ),
      actions: [
        PopupMenuButton<_MenuAction>(
          onSelected: (a) => _onMenu(a, record, images),
          itemBuilder: (_) => const [
            PopupMenuItem(value: _MenuAction.save, child: Text('儲存')),
            PopupMenuItem(value: _MenuAction.share, child: Text('分享')),
            PopupMenuItem(value: _MenuAction.gallery, child: Text('存到相簿')),
            PopupMenuItem(value: _MenuAction.delete, child: Text('刪除紀錄')),
          ],
        ),
      ],
    );
  }

  PreferredSizeWidget _buildMoveAppBar(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AppBar(
      backgroundColor: cs.primaryContainer,
      foregroundColor: cs.onPrimaryContainer,
      leading: IconButton(
        icon: const Icon(Icons.close),
        onPressed: () => setState(() {
          _moving = null;
          _confirmingDelete = false;
        }),
      ),
      title: const Text('移動模式：點目標位置'),
      actions: [
        IconButton(
          tooltip: '刪除',
          color: cs.error,
          icon: const Icon(Icons.delete_outline),
          onPressed: () => setState(() => _confirmingDelete = true),
        ),
      ],
    );
  }

  Widget _buildDeleteBar(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final styles = ref.watch(iconStylesProvider).valueOrNull ?? const <IconStyle>[];
    final style = styles.where((s) => s.id == _moving!.styleId).firstOrNull;
    final label = style == null ? '圖標' : styleLabel(style);
    return Container(
      color: cs.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text('刪除「$label」？', style: TextStyle(color: cs.onErrorContainer)),
          ),
          TextButton(
            onPressed: () => setState(() => _confirmingDelete = false),
            child: const Text('取消'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: cs.error),
            onPressed: () async {
              final files = await _db.deletePlacedIcon(_moving!.id);
              await ref.read(imageStoreProvider).deleteAll(files);
              Haptics.confirm();
              setState(() {
                _moving = null;
                _confirmingDelete = false;
              });
            },
            child: const Text('刪除'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomKeys(BuildContext context, List<RecordImage> images) {
    final n = images.length;
    final cs = Theme.of(context).colorScheme;
    final label = n == 0 ? '0 / 0' : '${(_carouselOpen ? _carouselIndex : _index) + 1} / $n';

    void step(int delta) {
      if (n == 0) return;
      if (_carouselOpen) {
        delta > 0
            ? _pageController?.nextPage(duration: _anim, curve: Curves.easeOut)
            : _pageController?.previousPage(duration: _anim, curve: Curves.easeOut);
      } else {
        if (n > 1) {
          // Wrapping around gets a firmer tap than a normal step.
          final next = _index + delta;
          next < 0 || next >= n ? Haptics.tap() : Haptics.tick();
        }
        setState(() {
          _index = (_index + delta + n) % n;
          _moving = null;
          _confirmingDelete = false;
        });
      }
    }

    return SafeArea(
      top: false,
      child: Container(
        height: 52,
        decoration: BoxDecoration(border: Border(top: BorderSide(color: cs.outlineVariant))),
        child: Row(
          children: [
            Expanded(
              child: IconButton(onPressed: () => step(-1), icon: const Icon(Icons.chevron_left)),
            ),
            Expanded(
              child: TextButton.icon(
                onPressed: () => setState(() {
                  if (_carouselOpen) {
                    _index = _carouselIndex;
                    _closeCarousel();
                  } else {
                    _openCarousel(n);
                  }
                }),
                icon: Icon(_carouselOpen ? Icons.check : Icons.photo_library_outlined),
                label: Text(label),
              ),
            ),
            Expanded(
              child: IconButton(onPressed: () => step(1), icon: const Icon(Icons.chevron_right)),
            ),
          ],
        ),
      ),
    );
  }

  static const _anim = Duration(milliseconds: 250);

  void _openCarousel(int n) {
    _placingStyleId = null;
    _moving = null;
    _confirmingDelete = false;
    _carouselIndex = _index;
    _pageController?.dispose();
    _pageController = PageController(
      viewportFraction: 0.78,
      initialPage: n > 1 ? ImageCarousel.loopBase * n + _index : 0,
    );
    _carouselOpen = true;
  }

  // ----------------------------------------------------------------- actions

  Future<void> _onTapImage(RecordImage image, Offset p) async {
    final placing = _placingStyleId;
    final moving = _moving;
    if (placing != null) {
      Haptics.confirm();
      setState(() => _placingStyleId = null);
      await _db.placeIcon(image.id, placing, p.dx, p.dy);
    } else if (moving != null) {
      Haptics.confirm();
      // One tap-move is one action: leave move mode afterwards.
      setState(() {
        _moving = null;
        _confirmingDelete = false;
      });
      await _db.movePlacedIcon(moving.id, p.dx, p.dy);
    }
  }

  void _onTapIcon(PlacedIcon icon) {
    Haptics.tick();
    setState(() {
      _confirmingDelete = false;
      if (_moving?.id == icon.id) {
        _moving = null;
      } else {
        _moving = icon;
        _placingStyleId = null;
      }
    });
  }

  Future<void> _addImages(int recordId, PickSource source, int oldCount) async {
    final images = await pickMenuImages(context, ref.read(imageStoreProvider), source);
    if (images.isEmpty) return;
    await _db.addRecordImages(recordId, images);
    setState(() {
      _closeCarousel();
      _index = oldCount;
    });
  }

  Future<void> _onCarouselLongPress(List<RecordImage> images, int index) async {
    final n = images.length;
    // GestureDetector.onLongPress gives no feedback of its own.
    Haptics.confirm();
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (index > 0)
              ListTile(
                leading: const Icon(Icons.arrow_back),
                title: const Text('左移'),
                onTap: () => Navigator.pop(context, 'left'),
              ),
            if (index < n - 1)
              ListTile(
                leading: const Icon(Icons.arrow_forward),
                title: const Text('右移'),
                onTap: () => Navigator.pop(context, 'right'),
              ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
              title: const Text('刪除…'),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;

    if (action == 'delete') {
      final ok = await confirmDelete(
        context,
        title: '刪除這張圖片？',
        message: '圖片上的圖標會一併刪除，無法復原。',
      );
      if (!ok) return;
      final files = await _db.deleteRecordImage(images[index].id);
      await ref.read(imageStoreProvider).deleteAll(files);
      setState(() {
        _closeCarousel();
        _index = index > 0 ? index - 1 : 0;
      });
      return;
    }

    final target = action == 'left' ? index - 1 : index + 1;
    final ids = images.map((e) => e.id).toList();
    final moved = ids.removeAt(index);
    ids.insert(target, moved);
    await _db.reorderRecordImages(ids);
    // Fired first: the page change below is a jump, and its own tick is then
    // dropped by the throttle in Haptics.
    Haptics.tap();
    final page = _pageController?.page?.round();
    setState(() => _carouselIndex = target);
    if (page != null && n > 1) _pageController?.jumpToPage(page - index + target);
  }

  Future<void> _rename(OrderRecord record) async {
    final name = await askText(context, title: '改名', initial: record.name);
    if (name != null) await _db.renameRecord(record.id, name);
  }

  Future<void> _onMenu(_MenuAction action, OrderRecord? record, List<RecordImage> images) async {
    if (record == null) return;
    switch (action) {
      case _MenuAction.save:
        await saveRecordAsRestaurant(context, ref, record.id);
      case _MenuAction.share:
      case _MenuAction.gallery:
        if (images.isEmpty) return;
        final all = images.length == 1
            ? false
            : await askChoice<bool>(
                context,
                title: action == _MenuAction.share ? '分享' : '存到相簿',
                options: const {'目前這張': false, '全部': true},
              );
        if (all == null || !mounted) return;
        await exportImages(
          context,
          ref,
          all ? images : [images[_index]],
          action == _MenuAction.share ? ExportTarget.share : ExportTarget.gallery,
        );
      case _MenuAction.delete:
        await deleteRecordWithConfirm(context, ref, record);
    }
  }

  // ------------------------------------------------------------ empty states

  Widget _buildNoRecord(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('點餐小幫手')),
      drawer: const AppDrawer(),
      body: Center(
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size(200, 64),
            textStyle: Theme.of(context).textTheme.titleLarge,
          ),
          onPressed: () => startNewRecord(context, ref),
          icon: const Icon(Icons.add, size: 28),
          label: const Text('新增'),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text('點擊畫面位置放置', style: TextStyle(color: cs.onPrimaryContainer)),
    );
  }
}

class _NoImages extends StatelessWidget {
  const _NoImages({required this.onPick});

  final void Function(PickSource source) onPick;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          OutlinedButton.icon(
            onPressed: () => onPick(PickSource.camera),
            icon: const Icon(Icons.photo_camera_outlined),
            label: const Text('拍照'),
          ),
          const SizedBox(width: 16),
          OutlinedButton.icon(
            onPressed: () => onPick(PickSource.gallery),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('相簿'),
          ),
        ],
      ),
    );
  }
}

/// Shared by the main screen and the record list.
Future<void> saveRecordAsRestaurant(BuildContext context, WidgetRef ref, int recordId) async {
  final name = await askText(context, title: '儲存為常用餐廳', hint: '餐廳名稱');
  if (name == null || !context.mounted) return;
  final db = ref.read(databaseProvider);
  final store = ref.read(imageStoreProvider);
  final source = await db.watchRecordImages(recordId).first;
  final copies = [
    for (final img in source)
      await store.duplicate(StoredImage(img.fileName, img.width, img.height)),
  ];
  final id = await db.createRestaurant(name, copies);
  if (!context.mounted) return;
  await Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => RestaurantEditScreen(restaurantId: id)),
  );
}

/// Shared by the main screen and the record list.
Future<void> deleteRecordWithConfirm(
  BuildContext context,
  WidgetRef ref,
  OrderRecord record,
) async {
  final ok = await confirmDelete(
    context,
    title: '刪除「${record.name}」？',
    message: '紀錄內的圖片與圖標會一併刪除，無法復原。',
  );
  if (!ok) return;
  final db = ref.read(databaseProvider);
  final files = await db.deleteRecord(record.id);
  await ref.read(imageStoreProvider).deleteAll(files);
  if (ref.read(currentRecordIdProvider) == record.id) {
    await ref.read(currentRecordIdProvider.notifier).open(await db.mostRecentlyOpenedRecordId());
  }
}
