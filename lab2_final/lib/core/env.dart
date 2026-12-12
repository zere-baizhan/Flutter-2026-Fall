/// The only file that knows the --dart-define variable names.
abstract final class Env {
  /// Catalogue: openFDA drug labels.
  static const drugsHost = String.fromEnvironment(
    'DRUGS_HOST',
    defaultValue: 'api.fda.gov',
  );

  /// Collection: MockAPI project host, e.g. abc123.mockapi.io.
  static const tasksHost = String.fromEnvironment(
    'TASKS_HOST',
    defaultValue: 'example.mockapi.io',
  );

  /// `http` only for the local mock server (tool/mock_server.dart).
  static const tasksScheme = String.fromEnvironment(
    'TASKS_SCHEME',
    defaultValue: 'https',
  );

  /// Auth: DummyJSON.
  static const authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );

  static const useFakes = bool.fromEnvironment('USE_FAKES');

  /// With USE_FAKES: which error the fakes throw (offline, 401, 404, 503, bad).
  static const fakeError = String.fromEnvironment('FAKE_ERROR');

  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
