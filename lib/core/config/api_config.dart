import 'dart:io';

import '../../app_config.dart';

abstract final class ApiConfig {
  /// The local development server's port, used while [AppConfig.baseUrl] is empty.
  static const _devPort = 8001;

  /// The server every request goes to: [AppConfig.baseUrl] (lib/app_config.dart).
  static String get baseUrl {
    final configured = AppConfig.baseUrl.trim();
    if (configured.isNotEmpty) {
      return configured.endsWith('/')
          ? configured.substring(0, configured.length - 1)
          : configured;
    }

    // Development: the Android emulator reaches this computer on 10.0.2.2.
    final host = Platform.isAndroid ? '10.0.2.2' : '127.0.0.1';
    return 'http://$host:$_devPort';
  }
}
