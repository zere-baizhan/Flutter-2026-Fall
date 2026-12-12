import 'app_settings.dart';
import 'settings_repository.dart';

/// In memory. For tests: a demo run keeps real preferences, they need no
/// network.
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([this.saved = const AppSettings()]);

  AppSettings saved;

  @override
  AppSettings load() => saved;

  @override
  Future<void> save(AppSettings settings) async => saved = settings;
}
