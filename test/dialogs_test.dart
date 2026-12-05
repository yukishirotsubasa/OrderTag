import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:order_tag/widgets/dialogs.dart';

void main() {
  Future<bool?> open(WidgetTester tester, String tapLabel) async {
    bool? answer;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => answer = await askTakeAnother(context, 3),
            child: const Text('go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('已拍 3 張'), findsOneWidget);
    await tester.tap(find.text(tapLabel));
    await tester.pumpAndSettle();
    return answer;
  }

  testWidgets('再拍一張 returns true', (tester) async {
    expect(await open(tester, '再拍一張'), isTrue);
  });

  testWidgets('完成 returns false', (tester) async {
    expect(await open(tester, '完成'), isFalse);
  });
}
