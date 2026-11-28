import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/catalog/zone_repository.dart';
import '../../../core/config/app_config_controller.dart';

/// The app version sent as `X-App-Version` (spec §6) so the server can apply
/// app-version targeting. The app has no package_info dependency, so this
/// mirrors `version:` in pubspec.yaml; override per build with
/// `--dart-define=APP_VERSION=2.4.0`.
const String kScreenAppVersion =
    String.fromEnvironment('APP_VERSION', defaultValue: '0.1.0');

/// Everything a Screen Builder request depends on. It is both the request's
/// headers/query and the disk-cache identity: a payload cached for one zone,
/// market, language or customer is never shown for another.
@immutable
class ScreenRequestContext {
  const ScreenRequestContext({
    this.zoneId,
    this.marketId = 0,
    this.language = 'en',
    this.token,
    this.userId,
    this.appVersion = kScreenAppVersion,
    this.platform = 'ios',
    this.lat,
    this.lng,
  });

  final int? zoneId;
  final int marketId;
  final String language;

  /// Sanctum bearer token when signed in (spec §6.1: identifies the customer
  /// for `order_again`).
  final String? token;

  /// Signed-in customer id. Part of the cache identity so one customer's
  /// "Order again" rail never flashes up for the next one on this device.
  final int? userId;
  final String appVersion;

  /// `ios`, `android` or `web`.
  final String platform;

  /// The picked delivery point, rounded to ~100 m (store distances).
  final double? lat;
  final double? lng;

  /// Disk-cache identity for [screenKey]: key + market + zone + language
  /// (spec §10), plus the customer.
  String cacheKey(String screenKey) =>
      '$screenKey|m$marketId|z${zoneId ?? '-'}|$language|u${userId ?? '-'}'
      '|g${lat == null ? '-' : '${lat!.toStringAsFixed(2)},${lng!.toStringAsFixed(2)}'}';

  /// `zone_id` (when known) and the delivery point for every screens endpoint.
  Map<String, String> get query => {
        if (zoneId != null) 'zone_id': '$zoneId',
        if (lat != null && lng != null) ...{
          'lat': lat!.toStringAsFixed(3),
          'lng': lng!.toStringAsFixed(3),
        },
      };

  Map<String, String> get headers => {
        'Accept': 'application/json',
        'Accept-Language': language,
        'X-App-Version': appVersion,
        'X-Platform': platform,
        if (token != null && token!.isNotEmpty)
          'Authorization': 'Bearer $token',
      };

  /// Reads the live app state: active zone, market, language and session.
  static ScreenRequestContext current() {
    final session =
        Get.isRegistered<SessionStore>() ? Get.find<SessionStore>() : null;
    final zone = Get.isRegistered<ZoneRepository>()
        ? Get.find<ZoneRepository>().activeZone
        : null;
    final market = Get.isRegistered<AppConfigController>()
        ? Get.find<AppConfigController>().market.id
        : 0;
    final token = session?.accessToken;
    final point = session?.deliveryPoint;
    return ScreenRequestContext(
      zoneId: zone?.id,
      marketId: market,
      language: Get.locale?.languageCode ?? 'en',
      token: token,
      userId: token == null ? null : session?.user?.id,
      platform: currentPlatform,
      lat: point?.lat,
      lng: point?.lng,
    );
  }

  static String get currentPlatform {
    if (kIsWeb) return 'web';
    if (Platform.isAndroid) return 'android';
    return 'ios';
  }
}
