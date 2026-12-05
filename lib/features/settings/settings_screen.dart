import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../widgets/haptics.dart';
import '../../widgets/sticker.dart';
import '../navigation.dart';

const appVersion = '1.0.0';

final _storageBytesProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(imageStoreProvider).totalBytes(),
);

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  /// Slider value while dragging; written to the DB on release.
  double? _draggingScale;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider).valueOrNull;
    final bytes = ref.watch(_storageBytesProvider).valueOrNull;
    final theme = Theme.of(context);
    final db = ref.read(databaseProvider);
    final scale = _draggingScale ?? settings?.globalScale ?? 1.0;

    return Scaffold(
      appBar: AppBar(title: const Text('設定')),
      drawer: const AppDrawer(),
      body: settings == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                ListTile(
                  title: const Text('圖標預設大小'),
                  trailing: Text('×${scale.toStringAsFixed(1)}（${(iconBaseHeight * scale).round()}dp）'),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Slider(
                    min: minIconScale,
                    max: maxIconScale,
                    divisions: 15,
                    value: scale,
                    onChanged: (v) {
                      if (v != scale) Haptics.tick();
                      setState(() => _draggingScale = v);
                    },
                    onChangeEnd: (v) async {
                      await db.updateSettings(globalScale: v);
                      if (mounted) setState(() => _draggingScale = null);
                    },
                  ),
                ),
                Container(
                  height: 76,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1EFE8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconSticker(type: IconType.text, content: '小辣', height: iconBaseHeight * scale),
                      const SizedBox(width: 12),
                      IconSticker(type: IconType.text, content: '2', height: iconBaseHeight * scale),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  title: const Text('快捷列「最近」數量'),
                  trailing: DropdownButton<int>(
                    value: settings.recentCount,
                    onChanged: (v) {
                      if (v != null) db.updateSettings(recentCount: v);
                    },
                    items: [
                      for (var i = 3; i <= 10; i++) DropdownMenuItem(value: i, child: Text('$i')),
                    ],
                  ),
                ),
                ListTile(
                  title: const Text('刪除前再確認'),
                  trailing: Text('固定開啟', style: theme.textTheme.bodySmall),
                ),
                const Divider(),
                ListTile(
                  title: const Text('儲存空間'),
                  trailing: Text(
                    bytes == null ? '' : '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                ListTile(
                  title: const Text('版本'),
                  trailing: Text(appVersion, style: theme.textTheme.bodySmall),
                ),
              ],
            ),
    );
  }
}
