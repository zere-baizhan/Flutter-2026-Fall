import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/auth/auth_gate.dart';
import 'features/auth/auth_model.dart';
import 'features/drugs/drug_repository.dart';
import 'features/drugs/drugs_model.dart';
import 'features/rounds/med_task.dart';
import 'features/rounds/rounds_model.dart';
import 'features/rounds/task_repository.dart';
import 'features/settings/app_settings.dart';
import 'features/settings/settings_model.dart';
import 'home_screen.dart';

/// Expects the repositories, AuthModel and SettingsModel above it (main.dart).
class WardRoundApp extends StatelessWidget {
  const WardRoundApp({super.key});

  @override
  Widget build(BuildContext context) {
    final signedIn = context.select<AuthModel, bool>((m) => m.signedIn);
    // A new key throws away everything below: open screens and the previous
    // nurse's data. That is how a 401 on any screen lands on login.
    return KeyedSubtree(
      key: ValueKey(signedIn),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: _roundsModel),
          ChangeNotifierProvider(create: _drugsModel),
        ],
        child: const _ThemedApp(),
      ),
    );
  }

  RoundsModel _roundsModel(BuildContext context) => RoundsModel(
    context.read<TaskRepository>(),
    onUnauthorized: context.read<AuthModel>().expire,
    filter: context.read<SettingsModel>().plannedOnly
        ? TaskStatus.planned
        : null,
  )..load();

  DrugsModel _drugsModel(BuildContext context) => DrugsModel(
    context.read<DrugRepository>(),
    onUnauthorized: context.read<AuthModel>().expire,
  );
}

class _ThemedApp extends StatelessWidget {
  const _ThemedApp();

  static const _seed = Color(0xFF00696B);

  @override
  Widget build(BuildContext context) {
    final theme = context.select<SettingsModel, AppTheme>((m) => m.theme);
    return MaterialApp(
      title: 'Ward Round',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: _seed),
      darkTheme: ThemeData(colorSchemeSeed: _seed, brightness: Brightness.dark),
      themeMode: switch (theme) {
        AppTheme.system => ThemeMode.system,
        AppTheme.light => ThemeMode.light,
        AppTheme.dark => ThemeMode.dark,
      },
      home: const AuthGate(home: HomeScreen()),
    );
  }
}
