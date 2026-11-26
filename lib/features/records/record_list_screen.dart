import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/thumbnail.dart';
import '../main_screen/main_screen.dart';
import '../navigation.dart';

class RecordListScreen extends ConsumerWidget {
  const RecordListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(recordSummariesProvider).valueOrNull ?? const <RecordSummary>[];
    final currentId = ref.watch(currentRecordIdProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('點餐紀錄')),
      drawer: const AppDrawer(),
      body: ListView.separated(
        itemCount: records.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final s = records[i];
          final isCurrent = s.record.id == currentId;
          return ListTile(
            tileColor: isCurrent ? cs.primaryContainer : null,
            leading: Thumbnail(fileName: s.thumbFile),
            title: Text(s.record.name),
            subtitle: Text(
              '${s.imageCount} 張圖・${s.iconCount} 個圖標${isCurrent ? '・目前開啟' : ''}',
            ),
            onTap: () async {
              await ref.read(currentRecordIdProvider.notifier).open(s.record.id);
              ref.read(pageProvider.notifier).go(AppPage.main);
            },
            trailing: PopupMenuButton<String>(
              onSelected: (action) async {
                switch (action) {
                  case 'rename':
                    final name = await askText(context, title: '改名', initial: s.record.name);
                    if (name != null) {
                      await ref.read(databaseProvider).renameRecord(s.record.id, name);
                    }
                  case 'save':
                    await saveRecordAsRestaurant(context, ref, s.record.id);
                  case 'delete':
                    await deleteRecordWithConfirm(context, ref, s.record);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'rename', child: Text('改名')),
                PopupMenuItem(value: 'save', child: Text('儲存')),
                PopupMenuItem(value: 'delete', child: Text('刪除…')),
              ],
            ),
          );
        },
      ),
    );
  }
}
