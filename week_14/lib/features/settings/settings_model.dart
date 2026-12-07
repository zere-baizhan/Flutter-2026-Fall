import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this._dark,
    this._city,
    this._avatarPath,
    this._devHost,
  });

  final SharedPreferencesAsync _prefs;

  bool _dark;
  String? _city;
  String? _avatarPath;
  String? _devHost;

  bool get dark => _dark;
  String? get city => _city;

  String? get avatarPath => _avatarPath;

  /// Debug-only API host override; applied on the next app start.
  String? get devHost => _devHost;

  Future<void> setDark(bool v) async {
    _dark = v;
    notifyListeners();
    await _prefs.setBool('darkMode', v);
  }

  Future<void> setCity(String? c) async {
    _city = c;
    notifyListeners();
    if (c == null) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', c);
    }
  }

  Future<void> setAvatar(String fullPath, String fileName) async {
    _avatarPath = fullPath;
    notifyListeners();
    await _prefs.setString('avatarFile', fileName);
  }

  Future<void> setDevHost(String? host) async {
    final h = (host == null || host.trim().isEmpty) ? null : host.trim();
    _devHost = h;
    notifyListeners();
    if (h == null) {
      await _prefs.remove('devHost');
    } else {
      await _prefs.setString('devHost', h);
    }
  }
}
