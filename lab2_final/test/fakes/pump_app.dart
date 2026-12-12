import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_final/app.dart';
import 'package:lab2_final/features/auth/auth_model.dart';
import 'package:lab2_final/features/auth/fake_auth_repository.dart';
import 'package:lab2_final/features/drugs/drug_repository.dart';
import 'package:lab2_final/features/drugs/fake_drug_repository.dart';
import 'package:lab2_final/features/rounds/fake_task_repository.dart';
import 'package:lab2_final/features/rounds/photo_store.dart';
import 'package:lab2_final/features/rounds/task_repository.dart';
import 'package:lab2_final/features/settings/app_settings.dart';
import 'package:lab2_final/features/settings/fake_settings_repository.dart';
import 'package:lab2_final/features/settings/settings_model.dart';
import 'package:provider/provider.dart';

import 'fake_secure_store.dart';

/// The whole app on fakes. Signed in unless [store] has no token.
Future<void> pumpApp(
  WidgetTester tester, {
  FakeSecureStore? store,
  FakeTaskRepository? tasks,
  FakeDrugRepository? drugs,
  FakeSettingsRepository? settings,
}) async {
  final auth = AuthModel(
    FakeAuthRepository(),
    store ?? FakeSecureStore('token'),
  );
  await auth.restore();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<DrugRepository>.value(value: drugs ?? FakeDrugRepository()),
        Provider<TaskRepository>.value(
          value: tasks ?? FakeTaskRepository(today: DateTime(2026, 12, 11)),
        ),
        Provider<PhotoStore>.value(value: FakePhotoStore()),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            settings ??
                FakeSettingsRepository(const AppSettings(welcomed: true)),
          ),
        ),
      ],
      child: const WardRoundApp(),
    ),
  );
  await tester.pumpAndSettle();
}
