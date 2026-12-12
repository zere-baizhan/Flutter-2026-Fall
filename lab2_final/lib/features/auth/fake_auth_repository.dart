import '../../core/api/api_exception.dart';
import 'auth_repository.dart';
import 'nurse.dart';

/// The same demo account as DummyJSON, without the network.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.fail, this.delay = Duration.zero});

  /// When set, every call throws it.
  final ApiException? fail;
  final Duration delay;

  static const username = 'emilys';
  static const password = 'emilyspass';
  static const _nurse = Nurse(
    username: username,
    firstName: 'Emily',
    lastName: 'Johnson',
  );

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail case final e?) throw e;
  }

  @override
  Future<Session> login(String name, String pass) async {
    await _wait();
    if (name != username || pass != password) throw const BadRequestException();
    return (token: 'fake-token', nurse: _nurse);
  }

  @override
  Future<Nurse> me() async {
    await _wait();
    return _nurse;
  }
}
