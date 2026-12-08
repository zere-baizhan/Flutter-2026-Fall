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

  /// Auth: DummyJSON.
  static const authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );

  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
