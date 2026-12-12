import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';
import 'nurse.dart';

enum AuthStatus { checking, signedOut, signedIn }

class AuthModel extends ChangeNotifier {
  AuthModel(this._repo, this._store);

  final AuthRepository _repo;
  final SecureStore _store;

  AuthStatus _status = AuthStatus.checking;
  Nurse? _nurse;
  bool _submitting = false;
  bool _expired = false;
  ApiException? _error;

  AuthStatus get status => _status;
  bool get signedIn => _status == AuthStatus.signedIn;

  /// null when signed in offline: the token is there, the name is not.
  Nurse? get nurse => _nurse;
  bool get submitting => _submitting;

  /// The session ended by itself, so login explains why it is on the screen.
  bool get expired => _expired;
  ApiException? get error => _error;

  /// At launch: is there a token, and is it still good?
  Future<void> restore() async {
    if (await _store.readToken() == null) {
      _set(AuthStatus.signedOut);
      return;
    }
    try {
      _nurse = await _repo.me();
      _set(AuthStatus.signedIn);
    } on UnauthorizedException {
      await expire();
    } on ApiException {
      // offline or a broken server does not prove the token is bad
      _set(AuthStatus.signedIn);
    }
  }

  Future<void> login(String username, String password) async {
    if (_submitting) return; //double taps guard
    _submitting = true;
    _error = null;
    _expired = false;
    notifyListeners();
    try {
      final session = await _repo.login(username.trim(), password);
      await _store.saveToken(session.token);
      _nurse = session.nurse;
      _status = AuthStatus.signedIn;
    } on ApiException catch (e) {
      _error = e;
    }
    _submitting = false;
    notifyListeners();
  }

  Future<void> signOut() => _leave(expired: false);

  /// Any 401 ends here.
  Future<void> expire() => _leave(expired: true);

  Future<void> _leave({required bool expired}) async {
    await _store.clear();
    _nurse = null;
    _error = null;
    _expired = expired;
    _set(AuthStatus.signedOut);
  }

  void _set(AuthStatus status) {
    _status = status;
    notifyListeners();
  }
}
