import 'package:shared_preferences/shared_preferences.dart';

import 'app_settings.dart';

abstract interface class SettingsRepository {
  AppSettings load();
  Future<void> save(AppSettings settings);
}

class PrefsSettingsRepository implements SettingsRepository {
  PrefsSettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _theme = 'theme';
  static const _ward = 'ward';
  static const _plannedOnly = 'planned_only';
  static const _welcomed = 'welcomed';

  @override
  AppSettings load() => AppSettings(
    theme:
        AppTheme.values.asNameMap()[_prefs.getString(_theme)] ??
        AppTheme.system,
    ward: _prefs.getString(_ward) ?? wards.first,
    plannedOnly: _prefs.getBool(_plannedOnly) ?? false,
    welcomed: _prefs.getBool(_welcomed) ?? false,
  );

  @override
  Future<void> save(AppSettings s) async {
    await _prefs.setString(_theme, s.theme.name);
    await _prefs.setString(_ward, s.ward);
    await _prefs.setBool(_plannedOnly, s.plannedOnly);
    await _prefs.setBool(_welcomed, s.welcomed);
  }
}
