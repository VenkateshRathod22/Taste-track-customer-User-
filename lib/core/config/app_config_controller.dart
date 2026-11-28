import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../auth/session_store.dart';
import '../i18n/locale_controller.dart';
import 'app_bootstrap.dart';
import 'bootstrap_repository.dart';

/// Owns the market the app is running in.
///
/// Hydrated synchronously from the session cache before the first frame, so
/// every price on the first screen is already in the right currency, then
/// refreshed from the API in the background and whenever the zone changes.
class AppConfigController extends GetxService {
  AppConfigController({
    required SessionStore sessionStore,
    BootstrapRepository? repository,
  })  : _session = sessionStore,
        _repository = repository ?? BootstrapRepository() {
    final cached = _session.bootstrapJson;
    _bootstrap = Rx<AppBootstrap?>(
      cached == null ? null : _tryParse(cached),
    );
  }

  final SessionStore _session;
  final BootstrapRepository _repository;

  late final Rx<AppBootstrap?> _bootstrap;

  AppBootstrap? get bootstrap => _bootstrap.value;

  /// The bootstrap as an observable, for things that follow it (the brand
  /// colour in main.dart).
  Rx<AppBootstrap?> get bootstrapRx => _bootstrap;

  MarketInfo get market => _bootstrap.value?.market ?? MarketInfo.fallback;

  AppBranding get branding => _bootstrap.value?.branding ?? const AppBranding();

  bool get isLoaded => _bootstrap.value != null;

  /// The market's ISO country code — the default for addresses and the phone
  /// picker until a place lookup supplies something more specific.
  static String get currentCountryCode =>
      Get.isRegistered<AppConfigController>()
          ? Get.find<AppConfigController>().market.countryCode
          : MarketInfo.fallback.countryCode;

  /// Whether the market writes its currency symbol after the amount.
  static bool get currentSymbolSuffix => Get.isRegistered<AppConfigController>()
      ? Get.find<AppConfigController>().market.symbolSuffix
      : MarketInfo.fallback.symbolSuffix;

  /// Whether the camera search (Snap to Shop) can be offered. Read inside an
  /// Obx to follow a bootstrap refresh.
  bool get snapToShop => _bootstrap.value?.snapToShop ?? false;

  static bool get snapToShopAvailable => Get.isRegistered<AppConfigController>()
      ? Get.find<AppConfigController>().snapToShop
      : false;

  /// The operator's brand name, for copy that would otherwise hard-code one.
  static String get currentSiteTitle => Get.isRegistered<AppConfigController>()
      ? Get.find<AppConfigController>().branding.siteTitle
      : const AppBranding().siteTitle;

  Future<void> refresh({int? zoneId}) async {
    try {
      final zone = zoneId ?? (_session.zoneJson?['id'] as int?);
      final next = await _repository.fetch(
        zoneId: zone,
        auth: _session.accessToken != null,
      );
      _bootstrap.value = next;
      await _session.saveBootstrap(next.toJson());
      await _reconcileLanguage(next);
    } catch (error) {
      // The cached market keeps prices rendering; a failed refresh is not
      // worth interrupting the customer for.
      debugPrint('bootstrap refresh failed: $error');
    }
  }

  /// A saved language the operator has since disabled falls back to one
  /// that is still offered (LocaleController.reconcileWithEnabled).
  Future<void> _reconcileLanguage(AppBootstrap next) async {
    if (!Get.isRegistered<LocaleController>() || next.languages.isEmpty) return;
    await Get.find<LocaleController>().reconcileWithEnabled(
      next.languages.map((l) => l.code),
      marketDefault: next.market.defaultLocale,
      platformDefault:
          next.languages.firstWhereOrNull((l) => l.isDefault)?.code,
    );
  }

  static AppBootstrap? _tryParse(Map<String, dynamic> json) {
    try {
      return AppBootstrap.fromJson(json);
    } catch (_) {
      return null;
    }
  }
}
