import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../widgets/sticker.dart';

/// Pinned styles | divider | recent styles, plus a fixed "+" at the end.
class ShortcutBar extends ConsumerWidget {
  const ShortcutBar({
    super.key,
    required this.selectedStyleId,
    required this.onSelect,
    required this.onAdd,
  });

  final int? selectedStyleId;
  final void Function(IconStyle style) onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shortcuts = ref.watch(shortcutStylesProvider);
    final theme = Theme.of(context);

    Widget chip(IconStyle style) {
      final selected = style.id == selectedStyleId;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => onSelect(style),
          child: Container(
            constraints: const BoxConstraints(minWidth: 40),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? theme.colorScheme.primaryContainer : null,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: selected ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                width: selected ? 2 : 1,
              ),
            ),
            child: IconSticker.style(style, height: 24),
          ),
        ),
      );
    }

    return Container(
      height: 52,
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              children: [
                for (final s in shortcuts.pinned) chip(s),
                if (shortcuts.pinned.isNotEmpty && shortcuts.recent.isNotEmpty)
                  const VerticalDivider(width: 12, indent: 4, endIndent: 4),
                for (final s in shortcuts.recent) chip(s),
              ],
            ),
          ),
          IconButton(
            tooltip: '新增圖標',
            onPressed: onAdd,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
