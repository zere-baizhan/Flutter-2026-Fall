import 'package:week_13/core/storage/secure_store.dart';

/// SecureStore without the Keychain: keeps the token in memory.
class FakeSecureStore implements SecureStore {
  String? _token;

  @override
  Future<void> saveToken(String token) async => _token = token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> clear() async => _token = null;
}
