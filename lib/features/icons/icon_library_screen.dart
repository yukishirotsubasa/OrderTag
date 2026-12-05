import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/haptics.dart';
import '../../widgets/sticker.dart';
import '../navigation.dart';
import 'icon_editor_screen.dart';

class IconLibraryScreen extends ConsumerStatefulWidget {
  const IconLibraryScreen({super.key});

  @override
  ConsumerState<IconLibraryScreen> createState() => _IconLibraryScreenState();
}

class _IconLibraryScreenState extends ConsumerState<IconLibraryScreen> {
  /// Local order so drag-reorder shows immediately before the stream updates.
  List<IconStyle>? _optimisticPinned;

  /// Rows swiped away; filtered out at once (Dismissible must leave the tree
  /// before the DB stream catches up).
  final _dismissed = <int>{};

  AppDatabase get _db => ref.read(databaseProvider);

  void _edit(int? styleId) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => IconEditorScreen(styleId: styleId)),
  );

  @override
  Widget build(BuildContext context) {
    final styles = ref.watch(iconStylesProvider).valueOrNull ?? const <IconStyle>[];
    final usage = ref.watch(styleUsageProvider).valueOrNull ?? const <int, int>{};
    final settings = ref.watch(settingsProvider).valueOrNull;
    final theme = Theme.of(context);

    final visible = styles.where((s) => !s.hidden && !_dismissed.contains(s.id));
    final pinned = _optimisticPinned ??
        (visible.where((s) => s.pinned).toList()..sort((a, b) => a.pinOrder.compareTo(b.pinOrder)));
    final others = visible.where((s) => !s.pinned).toList()
      ..sort((a, b) => (b.lastUsedAt ?? DateTime(0)).compareTo(a.lastUsedAt ?? DateTime(0)));
    final history = styles.where((s) => s.hidden).toList();

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(text, style: theme.textTheme.labelMedium),
    );

    String scaleText(IconStyle s) =>
        '×${(s.sizeOverride ?? settings?.globalScale ?? 1.0).toStringAsFixed(1)}';

    return Scaffold(
      appBar: AppBar(title: const Text('圖標庫')),
      drawer: const AppDrawer(),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: () => _edit(null),
                icon: const Icon(Icons.add),
                label: const Text('新增圖標'),
              ),
            ),
          ),
          if (pinned.isNotEmpty) ...[
            SliverToBoxAdapter(child: header('常用')),
            SliverReorderableList(
              itemCount: pinned.length,
              onReorderStart: (_) => Haptics.tick(),
              onReorderEnd: (_) => Haptics.tap(),
              onReorder: (oldIndex, newIndex) async {
                final list = [...pinned];
                if (newIndex > oldIndex) newIndex -= 1;
                list.insert(newIndex, list.removeAt(oldIndex));
                setState(() => _optimisticPinned = list);
                await _db.reorderPinned([for (final s in list) s.id]);
                if (mounted) setState(() => _optimisticPinned = null);
              },
              itemBuilder: (context, i) {
                final s = pinned[i];
                return Material(
                  key: ValueKey(s.id),
                  child: _swipeToRemove(
                    s,
                    usage,
                    _row(
                      s,
                      leading: ReorderableDragStartListener(
                        index: i,
                        child: const Icon(Icons.drag_indicator),
                      ),
                      trailing: scaleText(s),
                    ),
                  ),
                );
              },
            ),
          ],
          if (others.isNotEmpty) ...[
            SliverToBoxAdapter(child: header('其他')),
            SliverList.list(
              children: [
                for (final s in others)
                  _swipeToRemove(
                    s,
                    usage,
                    _row(s, leading: const SizedBox(width: 24), trailing: scaleText(s)),
                  ),
              ],
            ),
          ],
          if (history.isNotEmpty) ...[
            SliverToBoxAdapter(child: header('歷史圖標')),
            SliverList.list(
              children: [for (final s in history) _historyRow(s, usage[s.id] ?? 0)],
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _row(IconStyle s, {required Widget leading, required String trailing}) {
    final theme = Theme.of(context);
    return ListTile(
      key: ValueKey('row${s.id}'),
      onTap: () => _edit(s.id),
      leading: leading,
      title: Align(alignment: Alignment.centerLeft, child: IconSticker.style(s, height: 28)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(trailing, style: theme.textTheme.bodySmall),
          IconButton(
            tooltip: s.pinned ? '取消釘選' : '釘選',
            onPressed: () {
              Haptics.tick();
              _db.setPinned(s.id, !s.pinned);
            },
            icon: Icon(
              s.pinned ? Icons.push_pin : Icons.push_pin_outlined,
              color: s.pinned ? theme.colorScheme.primary : theme.colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }

  Widget _swipeToRemove(IconStyle s, Map<int, int> usage, Widget child) {
    final cs = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey('dismiss${s.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: cs.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(Icons.delete_outline, color: cs.onErrorContainer),
      ),
      confirmDismiss: (_) async {
        // Used styles are only hidden (reversible), so no confirmation.
        if ((usage[s.id] ?? 0) > 0) return true;
        return confirmDelete(context, title: '刪除「${styleLabel(s)}」？');
      },
      // Light tick when the swipe passes the point of no return.
      onUpdate: (d) {
        if (d.reached && !d.previousReached) Haptics.tick();
      },
      onDismissed: (_) async {
        final messenger = ScaffoldMessenger.of(context);
        final hidden = (usage[s.id] ?? 0) > 0;
        setState(() => _dismissed.add(s.id));
        final files = await _db.removeStyle(s.id);
        await ref.read(imageStoreProvider).deleteAll(files);
        // Unused styles went through a confirm dialog; used ones are only
        // hidden, so they get a light tap and an undo instead.
        if (!hidden) return;
        Haptics.tap();
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('「${styleLabel(s)}」已移到歷史圖標'),
              action: SnackBarAction(
                label: '復原',
                onPressed: () async {
                  await _db.restoreStyle(s.id);
                  // removeStyle also unpinned it.
                  if (s.pinned) await _db.setPinned(s.id, true);
                  if (mounted) setState(() => _dismissed.remove(s.id));
                },
              ),
            ),
          );
      },
      child: child,
    );
  }

  Widget _historyRow(IconStyle s, int count) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      leading: const SizedBox(width: 24),
      title: Row(
        children: [
          Opacity(opacity: 0.6, child: IconSticker.style(s, height: 28)),
          const SizedBox(width: 12),
          Text('用於 $count 處', style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: '還原',
            onPressed: () async {
              Haptics.tick();
              await _db.restoreStyle(s.id);
              setState(() => _dismissed.remove(s.id));
            },
            icon: const Icon(Icons.restore),
          ),
          IconButton(
            tooltip: '刪除',
            color: cs.error,
            onPressed: () async {
              final ok = await confirmDelete(
                context,
                title: '刪除歷史圖標「${styleLabel(s)}」？',
                message: '會一併移除所有紀錄裡的同樣式圖標（共 $count 處），無法復原。',
              );
              if (!ok) return;
              final files = await _db.deleteStyleEverywhere(s.id);
              await ref.read(imageStoreProvider).deleteAll(files);
            },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
