/// The only file that knows the --dart-define variable names.
///
/// Values are baked in at build time:
///   flutter run --dart-define=USE_FAKES=true
///   flutter run --dart-define-from-file=env/local.json
abstract final class Env {
  static const host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'jsonplaceholder.typicode.com',
  );
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
