import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:order_tag/app.dart';
import 'package:order_tag/data/database.dart';
import 'package:order_tag/data/image_store.dart';
import 'package:order_tag/data/providers.dart';

void main() {
  late AppDatabase db;
  late Directory dir;

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
    );
    dir = Directory.systemTemp.createTempSync('order_tag_test');
  });

  tearDown(() => dir.deleteSync(recursive: true));

  /// Unmounts the app and closes the database inside the test zone so no
  /// drift timers outlive the widget tree.
  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await db.close();
  }

  Widget app() => ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      imageStoreProvider.overrideWithValue(ImageStore(dir)),
    ],
    child: const OrderTagApp(),
  );

  testWidgets('empty state shows the big add button and the new-record menu', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.text('新增'), findsOneWidget);
    await tester.tap(find.text('新增'));
    await tester.pumpAndSettle();

    expect(find.text('拍照'), findsOneWidget);
    expect(find.text('相簿（可多選）'), findsOneWidget);
    expect(find.text('常用餐廳'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('drawer navigates to the icon library with built-in icons', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('圖標庫'));
    await tester.pumpAndSettle();

    expect(find.text('新增圖標'), findsOneWidget);
    expect(find.text('其他'), findsOneWidget);
    expect(find.text('歷史圖標'), findsNothing);
    await finish(tester);
  });
}
