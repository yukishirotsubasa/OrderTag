import 'package:flutter/material.dart';

import 'features/main_screen/main_screen.dart';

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
      home: const MainScreen(),
    );
  }
}
