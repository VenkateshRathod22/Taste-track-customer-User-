import '../../app_config.dart';

abstract final class ApiConfig {
  /// Production backend URL.
  static const String _productionBaseUrl = 'https://tastentrack.com';

  /// Base URL for all API requests.
  static String get baseUrl {
    final configured = AppConfig.baseUrl.trim();

    final url = configured.isNotEmpty ? configured : _productionBaseUrl;

    return url.replaceFirst(RegExp(r'/+$'), '');
  }
}
