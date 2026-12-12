import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_final/features/settings/app_settings.dart';
import 'package:lab2_final/features/settings/fake_settings_repository.dart';
import 'package:lab2_final/features/settings/settings_model.dart';
import 'package:lab2_final/features/settings/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_secure_store.dart';
import '../../fakes/pump_app.dart';

void main() {
  test('settings survive a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final model = SettingsModel(PrefsSettingsRepository(prefs));
    await model.setTheme(AppTheme.dark);
    await model.setWard('Surgery');

    final restarted = SettingsModel(PrefsSettingsRepository(prefs));

    expect(restarted.theme, AppTheme.dark);
    expect(restarted.ward, 'Surgery');
  });

  test('a change is announced once and saved', () async {
    final repo = FakeSettingsRepository();
    final model = SettingsModel(repo);
    var changes = 0;
    model.addListener(() => changes++);

    await model.setPlannedOnly(true);

    expect(changes, 1);
    expect(repo.saved.plannedOnly, isTrue);
  });

  testWidgets('dark theme at once; sign out asks, then shows login', (
    tester,
  ) async {
    final store = FakeSecureStore('token');
    await pumpApp(tester, store: store);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Like the phone'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark').last);
    await tester.pumpAndSettle();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(store.token, 'token'); // only asked so far
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(store.token, isNull);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
