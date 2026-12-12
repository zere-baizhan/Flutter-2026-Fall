import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_final/core/api/api_exception.dart';
import 'package:lab2_final/features/rounds/fake_task_repository.dart';

import '../../fakes/pump_app.dart';

void main() {
  FakeTaskRepository fake({ApiException? fail, bool empty = false}) =>
      FakeTaskRepository(
        today: DateTime(2026, 12, 11),
        fail: fail,
        empty: empty,
      );

  testWidgets('a 503 shows its status; Retry recovers', (tester) async {
    final tasks = fake(fail: const ServerException(503));
    await pumpApp(tester, tasks: tasks);
    expect(find.textContaining('503'), findsOneWidget);

    tasks.fail = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Marat T.'), findsOneWidget);
  });

  testWidgets('an empty round offers the form', (tester) async {
    await pumpApp(tester, tasks: fake(empty: true));
    await tester.tap(find.text('Add a dose'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter the patient'), findsOneWidget);
    expect(find.text('Choose a drug'), findsOneWidget);
    expect(find.text('Enter the dose'), findsOneWidget);
  });

  testWidgets('add a dose, drug picked from the search', (tester) async {
    await pumpApp(tester, tasks: fake(empty: true));
    await tester.tap(find.text('Add a dose'));
    await tester.pumpAndSettle();
    Finder field(String label) => find.widgetWithText(TextFormField, label);
    await tester.enterText(field('Patient'), 'Test Patient');
    await tester.enterText(field('Room'), '9');
    await tester.enterText(field('Dose'), '10 mg');
    await tester.tap(find.text('Choose'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Drug name'), 'zyr');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Zyrtec'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Test Patient'), findsOneWidget);
    expect(find.text('Room 9 · Zyrtec 10 mg'), findsOneWidget);
  });

  testWidgets('Give asks first, then the dose is given', (tester) async {
    final tasks = fake();
    await pumpApp(tester, tasks: tasks);
    await tester.tap(find.textContaining('Marat T.'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Give'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect((await tasks.getById('4')).givenAt, isNull);

    await tester.tap(find.text('Give'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Given'));
    await tester.pumpAndSettle();
    expect((await tasks.getById('4')).givenAt, isNotNull);
    expect(find.text('Package photo'), findsOneWidget);
  });

  testWidgets('at 600 px the dose opens beside the list', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(600, 900);
    addTearDown(tester.view.reset);
    await pumpApp(tester, tasks: fake());
    expect(find.text('No dose selected'), findsOneWidget);

    await tester.tap(find.textContaining('Marat T.'));
    await tester.pumpAndSettle();

    expect(find.text('Give'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('a small phone with the largest font does not overflow', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester, tasks: fake());
    await tester.tap(find.textContaining('Aigerim S.').first);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
