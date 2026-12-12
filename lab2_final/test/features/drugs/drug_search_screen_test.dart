import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_final/features/drugs/fake_drug_repository.dart';

import '../../fakes/pump_app.dart';

void main() {
  Future<void> search(WidgetTester tester, String text) async {
    await tester.tap(find.text('Drugs'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(const Duration(milliseconds: 500)); // debounce
    await tester.pumpAndSettle();
  }

  testWidgets('type, find, open the warnings', (tester) async {
    await pumpApp(tester);
    await search(tester, 'tyl');
    await tester.tap(find.widgetWithText(ListTile, 'Tylenol'));
    await tester.pumpAndSettle();

    expect(find.text('Warnings'), findsOneWidget);
    expect(find.textContaining('Liver warning'), findsOneWidget);
  });

  testWidgets('no match says so', (tester) async {
    await pumpApp(tester);
    await search(tester, 'zzz');

    expect(find.text('Nothing found'), findsOneWidget);
  });

  testWidgets('"Load more" brings the next page', (tester) async {
    await pumpApp(tester, drugs: FakeDrugRepository(pageSize: 2));
    await search(tester, 'n');
    expect(find.text('Zyrtec'), findsNothing);

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Load more'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Zyrtec'), findsOneWidget);
    expect(find.text('Load more'), findsNothing);
  });
}
