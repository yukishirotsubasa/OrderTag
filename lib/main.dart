import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/database.dart';
import 'data/image_store.dart';
import 'data/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase(driftDatabase(name: 'order_tag'));
  final store = await ImageStore.open();
  final initialRecord = await db.mostRecentlyOpenedRecordId();

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        imageStoreProvider.overrideWithValue(store),
        initialRecordIdProvider.overrideWithValue(initialRecord),
      ],
      child: const OrderTagApp(),
    ),
  );
}
