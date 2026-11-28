import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// One cached `GET /api/screens/{key}` response.
class CachedScreen {
  const CachedScreen({
    required this.body,
    required this.etag,
    required this.savedAt,
    DateTime? fetchedAt,
  }) : fetchedAt = fetchedAt ?? savedAt;

  /// The raw response body (`{"data": {...}}`).
  final String body;

  /// The response's ETag, sent back as `If-None-Match`; null when the server
  /// sent none (then the entry is only an offline fallback).
  final String? etag;
  final DateTime savedAt;

  /// Device time [body] was received from the server. A cached or
  /// 304-reused body is parsed with this as `receivedAt`, so a
  /// deals_countdown keeps counting from the server clock of the original
  /// response rather than running long by the cache age (spec P2.10).
  final DateTime fetchedAt;

  Map<String, dynamic> toJson() => {
        'body': body,
        'etag': etag,
        'saved_at': savedAt.toIso8601String(),
        'fetched_at': fetchedAt.toUtc().toIso8601String(),
      };

  static CachedScreen? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final body = raw['body'];
    if (body is! String || body.isEmpty) return null;
    final savedAt = DateTime.tryParse(raw['saved_at'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0);
    return CachedScreen(
      body: body,
      etag: raw['etag'] as String?,
      savedAt: savedAt,
      // Entries written before fetched_at existed were saved on fetch.
      fetchedAt:
          DateTime.tryParse(raw['fetched_at'] as String? ?? '') ?? savedAt,
    );
  }
}

/// Last good screen payload + ETag per cache identity
/// (screen + market + zone + language + customer, see
/// `ScreenRequestContext.cacheKey`), kept in SharedPreferences — the store
/// the app already uses for its session, carts and bootstrap.
///
/// Bounded to [maxEntries] (least recently written evicted first) so
/// browsing many category pages can't grow it without limit.
class ScreenCache {
  ScreenCache({SharedPreferences? prefs, this.maxEntries = 40})
      : _prefs = prefs;

  static const _prefix = 'screen_cache_v1:';
  static const _indexKey = 'screen_cache_v1_index';

  final int maxEntries;
  SharedPreferences? _prefs;

  Future<SharedPreferences> get _store async =>
      _prefs ??= await SharedPreferences.getInstance();

  Future<CachedScreen?> read(String cacheKey) async {
    final prefs = await _store;
    final raw = prefs.getString('$_prefix$cacheKey');
    if (raw == null) return null;
    try {
      return CachedScreen.fromJson(jsonDecode(raw));
    } catch (_) {
      await prefs.remove('$_prefix$cacheKey');
      return null;
    }
  }

  Future<void> write(String cacheKey, CachedScreen entry) async {
    final prefs = await _store;
    await prefs.setString('$_prefix$cacheKey', jsonEncode(entry.toJson()));
    final index = List<String>.of(prefs.getStringList(_indexKey) ?? const [])
      ..remove(cacheKey)
      ..add(cacheKey);
    while (index.length > maxEntries) {
      await prefs.remove('$_prefix${index.removeAt(0)}');
    }
    await prefs.setStringList(_indexKey, index);
  }

  Future<void> remove(String cacheKey) async {
    final prefs = await _store;
    await prefs.remove('$_prefix$cacheKey');
    final index = List<String>.of(prefs.getStringList(_indexKey) ?? const [])
      ..remove(cacheKey);
    await prefs.setStringList(_indexKey, index);
  }

  /// Drops every cached screen (sign-out).
  Future<void> clear() async {
    final prefs = await _store;
    for (final key in prefs.getStringList(_indexKey) ?? const <String>[]) {
      await prefs.remove('$_prefix$key');
    }
    await prefs.remove(_indexKey);
  }
}
