import 'api_exception.dart';

/// Turns the FAKE_ERROR build variable into the exception the fakes throw.
ApiException? fakeErrorFrom(String name) => switch (name) {
  'offline' => const NoConnectionException(),
  '401' => const UnauthorizedException(),
  '404' => const NotFoundException(),
  '503' => const ServerException(503),
  'bad' => const BadResponseException('fake'),
  _ => null,
};
