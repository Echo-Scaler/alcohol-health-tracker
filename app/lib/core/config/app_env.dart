/// Runtime environment configuration supplied via `--dart-define`.
///
/// Secrets and production API URLs must never be hardcoded in source files.
abstract final class AppEnv {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000/api/v1',
  );
}
