import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:order_tag/app.dart';

void main() {
  testWidgets('App starts on main screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: OrderTagApp()));
    expect(find.text('點餐小幫手'), findsWidgets);
  });
}
