import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:week_13/features/settings/settings_model.dart';
import 'package:week_13/features/users/users_model.dart';
import 'package:week_13/features/users/users_screen.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  setUp(() {
    // SharedPreferences in memory: no disk in a test.
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('shows the offline view and Retry', (tester) async {
    const delay = Duration(milliseconds: 10);
    final model = UsersModel(FakeUserRepository(fail: true, delay: delay));
    final settings = SettingsModel(SharedPreferencesAsync(), dark: false);
    final loading = model.load();
    await tester.pump(delay); // fake time: the fake's delay passes instantly
    await loading;

    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: settings),
            ChangeNotifierProvider.value(value: model),
          ],
          child: const UsersScreen(),
        ),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(delay); // let the second load finish: no pending timers
  });
}
