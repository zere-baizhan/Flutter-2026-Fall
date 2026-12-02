import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:week_13/core/api/api_client.dart';
import 'package:week_13/core/api/api_exception.dart';
import 'package:week_13/features/users/user_repository.dart';
import 'package:week_13/features/users/users_cache.dart';

import '../../fakes/fake_secure_store.dart';

/// A repository whose "server" is the [handler] we pass in.
HttpUserRepository _repo(MockClientHandler handler) => HttpUserRepository(
  ApiClient(MockClient(handler), FakeSecureStore()),
  UsersCache(),
);

void main() {
  group('HttpUserRepository status → exception', () {
    test('404 → NotFoundException', () {
      final repo = _repo((_) async => http.Response('{"error":"gone"}', 404));

      expect(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('500 → ServerException', () {
      final repo = _repo((_) async => http.Response('oops', 500));

      expect(repo.getById(1), throwsA(isA<ServerException>()));
    });

    test('SocketException → NoConnectionException', () {
      final repo = _repo((_) async => throw const SocketException('down'));

      expect(repo.getById(1), throwsA(isA<NoConnectionException>()));
    });
  });

  test('lat as a number → BadResponseException, not a crash', () {
    const body = '''
[{"id": 1, "name": "Leanne Graham", "username": "Bret",
  "email": "Sincere@april.biz", "phone": "1-770", "website": null,
  "address": {"street": "Kulas Light", "suite": "Apt. 556",
    "city": "Gwenborough", "zipcode": "92998",
    "geo": {"lat": -37.3159, "lng": "81.1496"}},
  "company": {"name": "Romaguera-Crona", "catchPhrase": "x"}}]
''';
    final repo = _repo((_) async => http.Response(body, 200));

    expect(
      repo.getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          startsWith('users:'),
        ),
      ),
    );
  });
}
