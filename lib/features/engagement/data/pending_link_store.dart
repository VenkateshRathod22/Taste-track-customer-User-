import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:rapidmart_screens/rapidmart_screens.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_links.dart';

/// A content link (product, store, promotion, order…) opened before the
/// customer could see it — signed out, or still in account / location setup
/// (docs/ENGAGEMENT.md §Links). Held on disk, so it survives the app being
/// killed while the customer fetches an OTP, and opened once they land in
/// the app shell ([take]).
///
/// One link at a time (the newest wins). Invite links are not held here —
/// ReferralRepository keeps those for account setup. A held link expires
/// after [maxAge] and is dropped on sign-out ([clear]), so it can never open
/// for someone else or long after the tap.
class PendingLinkStore extends GetxService {
  PendingLinkStore({
    required SharedPreferences prefs,
    DateTime Function()? now,
    this.maxAge = const Duration(minutes: 30),
  })  : _prefs = prefs,
        _now = now ?? DateTime.now;

  final SharedPreferences _prefs;
  final DateTime Function() _now;
  final Duration maxAge;

  static const storageKey = 'pending_content_link';

  static PendingLinkStore? get maybe => Get.isRegistered<PendingLinkStore>()
      ? Get.find<PendingLinkStore>()
      : null;

  /// Whether [target] is a kind this store holds.
  static bool holds(Object target) =>
      target is ActionLinkTarget || target is OrderNumberLinkTarget;

  /// Remembers [target] (replacing any held link). Other kinds are ignored.
  Future<void> hold(Object target) async {
    final Map<String, dynamic>? body = switch (target) {
      ActionLinkTarget(:final action) => {
          'kind': 'action',
          'action': action.toJson(),
        },
      OrderNumberLinkTarget(:final number) => {
          'kind': 'order',
          'number': number,
        },
      _ => null,
    };
    if (body == null) return;
    body['at'] = _now().millisecondsSinceEpoch;
    await _prefs.setString(storageKey, jsonEncode(body));
  }

  /// The held link if it is still fresh (without removing it).
  AppLinkTarget? peek() {
    final raw = _prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map) return null;
      final at = json['at'];
      if (at is! int) return null;
      final age = _now().difference(DateTime.fromMillisecondsSinceEpoch(at));
      if (age.isNegative || age > maxAge) return null;
      return switch (json['kind']) {
        'action' => _action(json['action']),
        'order' => _order(json['number']),
        _ => null,
      };
    } catch (error) {
      debugPrint('pending link unreadable: $error');
      return null;
    }
  }

  /// The held link if still fresh; the store is emptied either way.
  AppLinkTarget? take() {
    final target = peek();
    if (_prefs.containsKey(storageKey)) _prefs.remove(storageKey);
    return target;
  }

  Future<void> clear() => _prefs.remove(storageKey);

  static AppLinkTarget? _action(Object? json) {
    final action = ScreenAction.fromJsonOrNull(json);
    return action == null ? null : ActionLinkTarget(action);
  }

  static AppLinkTarget? _order(Object? number) {
    final value = number is String ? number.trim() : '';
    return value.isEmpty ? null : OrderNumberLinkTarget(value);
  }
}
