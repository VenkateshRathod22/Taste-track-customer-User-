import 'dart:ui';

import 'package:get/get.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../auth/session_store.dart';

/// Owns the app's active language.
///
/// The choice is a device preference, not part of the session — logging out
/// leaves it alone, the same way dark mode does.
class LocaleController extends GetxController {
  LocaleController({required SessionStore sessionStore})
      : _session = sessionStore;

  final SessionStore _session;

  late final Rx<RapidLanguage> _language = resolveInitialLanguage(_session).obs;

  /// Observable rather than a straight read of [SessionStore] so an `Obx`
  /// that only shows this flag still has something to subscribe to.
  late final RxBool _followingDevice = (_session.languageCode == null).obs;

  RapidLanguage get language => _language.value;

  Locale get locale => _language.value.locale;

  bool get isRtl => _language.value.isRtl;

  /// Whether the user has ever picked a language, or we are still following
  /// the device locale. Drives the "Auto" badge on the settings row.
  bool get isFollowingDevice => _followingDevice.value;

  /// Resolved before `runApp` so the very first frame is already in the right
  /// language and direction — no English flash on an Arabic device.
  ///
  /// Order: the user's own saved choice; else the device locale, if it's one
  /// the app bundles; else the operator's market default from the last
  /// cached `/api/bootstrap` (read straight off [SessionStore] — the richer
  /// [AppConfigController] isn't registered yet at this point in startup);
  /// else English.
  static RapidLanguage resolveInitialLanguage(SessionStore session) {
    final saved = session.languageCode;
    if (saved != null) return RapidLanguages.byCode(saved);

    final deviceCode = PlatformDispatcher.instance.locale.languageCode;
    if (_isBundled(deviceCode)) return RapidLanguages.byCode(deviceCode);

    final marketDefault = session.bootstrapJson?['market'] is Map
        ? (session.bootstrapJson!['market'] as Map)['default_locale'] as String?
        : null;
    if (marketDefault != null && _isBundled(marketDefault)) {
      return RapidLanguages.byCode(marketDefault);
    }

    return RapidLanguages.fallback;
  }

  static bool _isBundled(String? code) {
    if (code == null || code.isEmpty) return false;
    final normalized = code.split(RegExp('[_-]')).first.toLowerCase();
    return RapidLanguages.supported.any((l) => l.code == normalized);
  }

  /// Called after each `/api/bootstrap`: if the language in use is one the
  /// operator has since disabled, fall back — device language, else the
  /// market default, else the platform default, else the first enabled one —
  /// and forget the saved choice, so the language screen shows (and ticks)
  /// a language it actually offers. [enabledCodes] empty = older backend,
  /// nothing to enforce.
  Future<void> reconcileWithEnabled(
    Iterable<String> enabledCodes, {
    String? marketDefault,
    String? platformDefault,
  }) async {
    final next = pickFallback(
      current: _language.value.code,
      enabled: enabledCodes,
      device: PlatformDispatcher.instance.locale.languageCode,
      marketDefault: marketDefault,
      platformDefault: platformDefault,
    );
    if (next == null) return;

    _language.value = RapidLanguages.byCode(next);
    _followingDevice.value = true;
    await _session.clearLanguageCode();
    Get.updateLocale(_language.value.locale);
  }

  /// The language to switch to, or null to keep [current]. Pure, for tests.
  static String? pickFallback({
    required String current,
    required Iterable<String> enabled,
    String? device,
    String? marketDefault,
    String? platformDefault,
  }) {
    String norm(String code) => code.split(RegExp('[_-]')).first.toLowerCase();
    final usable = enabled.map(norm).where(_isBundled).toSet();
    // Nothing the app can show is enabled: keep what works.
    if (usable.isEmpty || usable.contains(norm(current))) return null;

    for (final candidate in [device, marketDefault, platformDefault]) {
      if (candidate != null && usable.contains(norm(candidate))) {
        return norm(candidate);
      }
    }
    if (usable.contains(RapidLanguages.fallback.code)) {
      return RapidLanguages.fallback.code;
    }
    return RapidLanguages.supported
        .firstWhere((l) => usable.contains(l.code))
        .code;
  }

  Future<void> setLanguage(RapidLanguage next) async {
    if (next.code == _language.value.code) return;
    _language.value = next;
    _followingDevice.value = false;
    await _session.setLanguageCode(next.code);
    // GetMaterialApp reads `Get.locale`, so this rebuilds every live route with
    // the new locale — and GetX flips Directionality for RTL codes itself.
    Get.updateLocale(next.locale);
  }
}
