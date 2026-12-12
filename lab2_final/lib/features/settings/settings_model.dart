import 'package:flutter/foundation.dart';

import 'app_settings.dart';
import 'settings_repository.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(this._repo) : _settings = _repo.load();

  final SettingsRepository _repo;
  AppSettings _settings;

  AppTheme get theme => _settings.theme;
  String get ward => _settings.ward;
  bool get plannedOnly => _settings.plannedOnly;
  bool get welcomed => _settings.welcomed;

  Future<void> setTheme(AppTheme theme) =>
      _change(_settings.copyWith(theme: theme));

  Future<void> setWard(String ward) => _change(_settings.copyWith(ward: ward));

  Future<void> setPlannedOnly(bool value) =>
      _change(_settings.copyWith(plannedOnly: value));

  Future<void> finishWelcome() => _change(_settings.copyWith(welcomed: true));

  /// The screen changes at once; the disk catches up.
  Future<void> _change(AppSettings next) {
    _settings = next;
    notifyListeners();
    return _repo.save(next);
  }
}
