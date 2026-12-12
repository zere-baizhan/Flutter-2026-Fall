import '../../core/api/api_client.dart';
import '../../core/api/json.dart';
import 'nurse.dart';

typedef Session = ({String token, Nurse nurse});

abstract interface class AuthRepository {
  /// Wrong name or password → BadRequestException.
  Future<Session> login(String username, String password);

  /// Who the saved token belongs to. Bad or expired → UnauthorizedException.
  Future<Nurse> me();
}

class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api, {required this.host});

  final ApiClient _api;
  final String host;

  static const _shiftMinutes = 12 * 60;

  @override
  Future<Session> login(String username, String password) async {
    final r = await _api.post(Uri.https(host, '/auth/login'), {
      'username': username,
      'password': password,
      'expiresInMins': _shiftMinutes,
    });
    final body = _api.decode(r);
    return parseJson('auth/login', () {
      final map = body as Map<String, dynamic>;
      return (token: map.str('accessToken'), nurse: Nurse.fromJson(map));
    });
  }

  @override
  Future<Nurse> me() async {
    final r = await _api.get(Uri.https(host, '/auth/me'));
    final body = _api.decode(r);
    return parseJson(
      'auth/me',
      () => Nurse.fromJson(body as Map<String, dynamic>),
    );
  }
}
