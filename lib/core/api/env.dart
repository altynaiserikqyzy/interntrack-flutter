/// Compile-time configuration.
///
/// Build flags:
///   --dart-define=USE_FAKES=true
///   --dart-define=ENV_NAME=dev
class Env {
  const Env._();

  /// When true, repositories should return deterministic fake data
  /// instead of calling the network.
  static const bool useFakes = bool.fromEnvironment('USE_FAKES');

  /// Environment label shown on AboutScreen.
  static const String name = String.fromEnvironment(
    'ENV_NAME',
    defaultValue: 'prod',
  );

  /// Version shown on AboutScreen; can be overridden for release builds.
  static const String appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.1.0+2',
  );

  /// Public read-only catalogue (Remotive).
  static const String remotiveBaseUrl = 'https://remotive.com/api';

  /// CRUD collection of applications (MockAPI.io).
  static const String mockApiBaseUrl =
      'https://6b18154f130972d84bdcfc96.mockapi.io/api/v1';

  /// API host can be overridden for a local or deployed backend.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: mockApiBaseUrl,
  );

  /// Hosts for AboutScreen.
  static String get remotiveHost => Uri.parse(remotiveBaseUrl).host;
  static String get mockApiHost => Uri.parse(mockApiBaseUrl).host;
}
