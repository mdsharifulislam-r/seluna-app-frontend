class AppConfig {
  const AppConfig({
    this.appName = 'Seluna',
    this.apiBaseUrl = const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://shariful5003.binarybards.online/api/v1',
    ),
    this.apiSocketUrl = const String.fromEnvironment(
      'API_SOCKET_URL',
      defaultValue: 'https://shariful5003.binarybards.online',
    ),
    this.filesBaseUrl = const String.fromEnvironment(
      'FILES_BASE_URL',
      defaultValue: 'https://shariful5003.binarybards.online/files',
    ),
    this.enableNetworkLogs = const bool.fromEnvironment(
      'ENABLE_NETWORK_LOGS',
      defaultValue: true,
    ),
  });

  final String appName;
  final String apiBaseUrl;
  final String apiSocketUrl;
  final String filesBaseUrl;
  final bool enableNetworkLogs;
}
