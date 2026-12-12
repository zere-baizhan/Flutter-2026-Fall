import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_final/core/api/api_exception.dart';
import 'package:lab2_final/features/rounds/fake_task_repository.dart';
import 'package:lab2_final/features/settings/fake_settings_repository.dart';

import '../../fakes/fake_secure_store.dart';
import '../../fakes/pump_app.dart';

void main() {
  testWidgets('no token: login; after login: My round', (tester) async {
    await pumpApp(tester, store: FakeSecureStore());
    expect(find.textContaining('My round'), findsNothing);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your username'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);

    await tester.tap(find.text('Use the demo account'));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.textContaining('My round ·'), findsOneWidget);
  });

  testWidgets('the first launch starts with the welcome screen', (
    tester,
  ) async {
    await pumpApp(
      tester,
      store: FakeSecureStore(),
      settings: FakeSettingsRepository(),
    );
    expect(find.text('Welcome to Ward Round'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('a 401 deep inside the app returns to login', (tester) async {
    // a phone: on a wide screen the dose would open in a pane, not on top
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    final store = FakeSecureStore('token');
    final tasks = FakeTaskRepository(today: DateTime(2026, 12, 11));
    await pumpApp(tester, store: store, tasks: tasks);
    tasks.fail = const UnauthorizedException();

    await tester.tap(find.textContaining('Marat T.')); // pushes a screen
    await tester.pumpAndSettle();

    expect(find.textContaining('session expired'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    expect(store.token, isNull);
  });
}
