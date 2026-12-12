import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_final/core/api/api_exception.dart';
import 'package:lab2_final/features/auth/auth_model.dart';
import 'package:lab2_final/features/auth/fake_auth_repository.dart';

import '../../fakes/fake_secure_store.dart';

void main() {
  test('login saves the token; sign out removes it', () async {
    final store = FakeSecureStore();
    final model = AuthModel(FakeAuthRepository(), store);

    await model.login('emilys', 'emilyspass');
    expect(model.signedIn, isTrue);
    expect(store.token, 'fake-token');

    await model.signOut();
    expect(model.signedIn, isFalse);
    expect(store.token, isNull);
  });

  test('a wrong password keeps the nurse out', () async {
    final store = FakeSecureStore();
    final model = AuthModel(FakeAuthRepository(), store);

    await model.login('emilys', 'nope');

    expect(model.signedIn, isFalse);
    expect(model.error, isA<BadRequestException>());
    expect(store.token, isNull);
  });

  test('at launch an expired token leads to login', () async {
    final store = FakeSecureStore('old');
    final model = AuthModel(
      FakeAuthRepository(fail: const UnauthorizedException()),
      store,
    );

    await model.restore();

    expect(model.status, AuthStatus.signedOut);
    expect(model.expired, isTrue);
    expect(store.token, isNull);
  });

  test('at launch without a network the nurse stays signed in', () async {
    final store = FakeSecureStore('good');
    final model = AuthModel(
      FakeAuthRepository(fail: const NoConnectionException()),
      store,
    );

    await model.restore();

    expect(model.signedIn, isTrue);
    expect(store.token, 'good');
  });
}
