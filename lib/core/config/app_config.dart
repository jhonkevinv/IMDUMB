class AppConfig {
  final String apiBaseUrl;
  final String environment;
  final bool enableLogging;

  AppConfig({
    required this.apiBaseUrl,
    required this.environment,
    required this.enableLogging,
  });

  static AppConfig get dev => AppConfig(
        apiBaseUrl: 'https://api.themoviedb.org/3',
        environment: 'dev',
        enableLogging: true,
      );

  static AppConfig get prod => AppConfig(
        apiBaseUrl: 'https://api.themoviedb.org/3',
        environment: 'prod',
        enableLogging: false,
      );
}
