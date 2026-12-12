import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/api/fake_error.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/fake_auth_repository.dart';
import 'features/drugs/drug_cache.dart';
import 'features/drugs/drug_repository.dart';
import 'features/drugs/fake_drug_repository.dart';
import 'features/rounds/fake_task_repository.dart';
import 'features/rounds/photo_store.dart';
import 'features/rounds/task_repository.dart';
import 'features/settings/settings_model.dart';
import 'features/settings/settings_repository.dart';

typedef _Repositories = ({
  AuthRepository auth,
  DrugRepository drugs,
  TaskRepository tasks,
});

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  const store = SecureStore();
  final repos = Env.useFakes ? _fakes() : _real(store);
  runApp(
    MultiProvider(
      providers: [
        Provider<DrugRepository>.value(value: repos.drugs),
        Provider<TaskRepository>.value(value: repos.tasks),
        Provider<PhotoStore>(
          create: (_) => kIsWeb
              ? FakePhotoStore()
              : CameraPhotoStore(getApplicationDocumentsDirectory),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsModel(PrefsSettingsRepository(prefs)),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthModel(repos.auth, store)..restore(),
        ),
      ],
      child: const WardRoundApp(),
    ),
  );
}

_Repositories _fakes() {
  // a short wait, so the loading state can be seen at the demo
  const delay = Duration(milliseconds: 400);
  final fail = fakeErrorFrom(Env.fakeError);
  return (
    auth: FakeAuthRepository(delay: delay),
    // six drugs, four per page: "Load more" can be shown offline too
    drugs: FakeDrugRepository(fail: fail, delay: delay, pageSize: 4),
    tasks: FakeTaskRepository(fail: fail, delay: delay),
  );
}

_Repositories _real(SecureStore store) {
  final api = ApiClient(Client(), store, tokenHost: Env.authHost);
  return (
    auth: HttpAuthRepository(api, host: Env.authHost),
    drugs: HttpDrugRepository(
      api,
      DrugCache(getApplicationSupportDirectory),
      host: Env.drugsHost,
    ),
    tasks: HttpTaskRepository(
      api,
      host: Env.tasksHost,
      scheme: Env.tasksScheme,
    ),
  );
}
