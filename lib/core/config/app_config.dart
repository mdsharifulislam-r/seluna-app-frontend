class AppConfig {
  const AppConfig({
    this.appName = 'Seluna',
    this.apiBaseUrl = const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://172.252.13.115:5003/api/v1',
    ),
    this.apiSocketUrl = const String.fromEnvironment(
      'API_SOCKET_URL',
      defaultValue: 'http://172.252.13.115:5003',
    ),
    this.filesBaseUrl = const String.fromEnvironment(
      'FILES_BASE_URL',
      defaultValue: 'http://172.252.13.115:5003/files',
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
