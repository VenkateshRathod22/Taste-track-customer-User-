import '../crash/crash_reporting.dart';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_user.dart';

class SessionStore {
  SessionStore(this._prefs);

  final SharedPreferences _prefs;

  static const _onboardingKey = 'onboarding_complete';
  static const _tokenKey = 'access_token';
  static const _userKey = 'auth_user';
  static const _deliveryLabelKey = 'delivery_label';
  static const _deliveryAddressIdKey = 'delivery_address_id';
  static const _deliveryAddressNameKey = 'delivery_address_name';
  static const _zoneKey = 'delivery_zone';
  static const _guestAddressKey = 'guest_address';
  static const _deliveryPointKey = 'delivery_point';
  static const _darkModeKey = 'dark_mode_enabled';
  static const _languageKey = 'language_code';
  static const _bootstrapKey = 'app_bootstrap';
  static const _pushEnabledKey = 'push_notifications_enabled';
  static const _promoEnabledKey = 'promo_notifications_enabled';

  /// Device preferences, not session state — they survive logout.
  bool get pushEnabled => _prefs.getBool(_pushEnabledKey) ?? true;

  Future<void> setPushEnabled(bool value) async {
    await _prefs.setBool(_pushEnabledKey, value);
  }

  bool get promoEnabled => _prefs.getBool(_promoEnabledKey) ?? false;

  Future<void> setPromoEnabled(bool value) async {
    await _prefs.setBool(_promoEnabledKey, value);
  }

  bool get onboardingComplete => _prefs.getBool(_onboardingKey) ?? false;

  bool get darkModeEnabled => _prefs.getBool(_darkModeKey) ?? false;

  Future<void> setDarkModeEnabled(bool value) async {
    await _prefs.setBool(_darkModeKey, value);
  }

  /// Null until the user picks a language, so the first launch can follow the
  /// device locale instead of forcing English.
  String? get languageCode => _prefs.getString(_languageKey);

  Future<void> setLanguageCode(String value) async {
    await _prefs.setString(_languageKey, value);
  }

  /// Back to "follow the device" (e.g. the saved language was disabled).
  Future<void> clearLanguageCode() async {
    await _prefs.remove(_languageKey);
  }

  Future<void> setOnboardingComplete(bool value) async {
    await _prefs.setBool(_onboardingKey, value);
  }

  String? get accessToken => _prefs.getString(_tokenKey);

  AuthUser? get user {
    final raw = _prefs.getString(_userKey);
    if (raw == null) return null;
    return AuthUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  String? get deliveryLabel => _prefs.getString(_deliveryLabelKey);

  /// Last `GET /api/bootstrap` payload, so the first frame already knows
  /// the market's currency before the network answers.
  Map<String, dynamic>? get bootstrapJson {
    final raw = _prefs.getString(_bootstrapKey);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveBootstrap(Map<String, dynamic> json) async {
    await _prefs.setString(_bootstrapKey, jsonEncode(json));
  }

  Map<String, dynamic>? get zoneJson {
    final raw = _prefs.getString(_zoneKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> saveSession(
      {required String token, required AuthUser user}) async {
    await _prefs.setString(_tokenKey, token);
    await _prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<void> saveUser(AuthUser user) async {
    await _prefs.setString(_userKey, jsonEncode(user.toJson()));
    CrashReporting.setUser('${user.id}');
  }

  Future<void> clearSession() async {
    CrashReporting.setUser(null);
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_userKey);
    await _prefs.remove(_deliveryLabelKey);
    await _prefs.remove(_deliveryAddressIdKey);
    await _prefs.remove(_deliveryAddressNameKey);
    await _prefs.remove(_zoneKey);
    await _prefs.remove(_guestAddressKey);
    await _prefs.remove(_deliveryPointKey);
  }

  /// Coordinates of the place the customer is shopping for (the picked
  /// delivery address). Sent with Screen Builder requests so store rows can
  /// say how far each store is. Null until a location with a pin is picked.
  ({double lat, double lng})? get deliveryPoint {
    final raw = _prefs.getString(_deliveryPointKey);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map;
      final lat = (json['lat'] as num?)?.toDouble();
      final lng = (json['lng'] as num?)?.toDouble();
      return lat == null || lng == null ? null : (lat: lat, lng: lng);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDeliveryPoint(double? lat, double? lng) async {
    if (lat == null || lng == null) {
      await _prefs.remove(_deliveryPointKey);
      return;
    }
    await _prefs.setString(_deliveryPointKey, jsonEncode({'lat': lat, 'lng': lng}));
  }

  /// Where a signed-out customer is browsing (guest mode): the address
  /// fields they picked, saved to their account as the default once they
  /// sign in. Null when signed in or never picked.
  Map<String, dynamic>? get guestAddress {
    final raw = _prefs.getString(_guestAddressKey);
    if (raw == null) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveGuestAddress(Map<String, dynamic>? address) async {
    if (address == null) {
      await _prefs.remove(_guestAddressKey);
      return;
    }
    await _prefs.setString(_guestAddressKey, jsonEncode(address));
  }

  /// The saved address the customer picked to deliver to now. Separate from
  /// the account default, which only changes when they ask. Null = default.
  int? get deliveryAddressId => _prefs.getInt(_deliveryAddressIdKey);

  /// That address's label as saved (`Home`, `Work`, a custom name), for the
  /// Home header. Null when browsing somewhere that isn't a saved address.
  String? get deliveryAddressName => _prefs.getString(_deliveryAddressNameKey);

  /// Pass null to fall back to the account default.
  Future<void> saveDeliveryAddress({int? id, String? name}) async {
    if (id == null) {
      await _prefs.remove(_deliveryAddressIdKey);
      await _prefs.remove(_deliveryAddressNameKey);
      return;
    }
    await _prefs.setInt(_deliveryAddressIdKey, id);
    if (name == null || name.trim().isEmpty) {
      await _prefs.remove(_deliveryAddressNameKey);
    } else {
      await _prefs.setString(_deliveryAddressNameKey, name.trim());
    }
  }

  Future<void> saveDeliveryLabel(String label) async {
    await _prefs.setString(_deliveryLabelKey, label);
  }

  Future<void> saveZone(Map<String, dynamic>? zone) async {
    if (zone == null) {
      await _prefs.remove(_zoneKey);
      return;
    }
    await _prefs.setString(_zoneKey, jsonEncode(zone));
  }

  static const _localRecentKey = 'local_recent_searches';

  List<String> localRecentSearches({int limit = 8}) {
    final raw = _prefs.getString(_localRecentKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<String>()
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .take(limit)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveLocalRecentSearches(List<String> queries) async {
    final cleaned = queries
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .take(8)
        .toList(growable: false);
    await _prefs.setString(_localRecentKey, jsonEncode(cleaned));
  }

  Future<void> clearLocalRecentSearches() async {
    await _prefs.remove(_localRecentKey);
  }
}
