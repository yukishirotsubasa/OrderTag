import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/icons/icon_library_screen.dart';
import 'features/main_screen/main_screen.dart';
import 'features/navigation.dart';
import 'features/records/record_list_screen.dart';
import 'features/restaurants/restaurant_list_screen.dart';
import 'features/settings/settings_screen.dart';

class OrderTagApp extends StatelessWidget {
  const OrderTagApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '點餐小幫手',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF378ADD)),
      ),
      home: const _HomeShell(),
    );
  }
}

/// Switches between the top-level pages reachable from the drawer.
/// System back on a non-main page returns to the main screen.
class _HomeShell extends ConsumerWidget {
  const _HomeShell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(pageProvider);
    final child = switch (page) {
      AppPage.main => const MainScreen(),
      AppPage.records => const RecordListScreen(),
      AppPage.restaurants => const RestaurantListScreen(),
      AppPage.icons => const IconLibraryScreen(),
      AppPage.settings => const SettingsScreen(),
    };
    if (page == AppPage.main) return child;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ref.read(pageProvider.notifier).go(AppPage.main);
      },
      child: child,
    );
  }
}
