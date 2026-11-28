import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:rapidmart_screens/rapidmart_screens.dart';

import '../../../core/config/api_config.dart';
import '../../../core/network/http_client.dart';
import 'screen_cache.dart';
import 'screen_request_context.dart';

/// Where a [ScreenSnapshot] came from.
enum ScreenSource {
  /// The last good payload on disk for this screen/market/zone/language.
  cache,

  /// `assets/screens/{key}.json` — first launch / offline only.
  bundled,

  /// A fresh 200 from the API.
  network,
}

/// A parsed screen plus its provenance.
class ScreenSnapshot {
  const ScreenSnapshot({
    required this.payload,
    required this.source,
    this.etag,
    this.notModified = false,
  });

  final ScreenPayload payload;
  final ScreenSource source;
  final String? etag;

  /// The server answered 304: [payload] is the cached copy, still current.
  final bool notModified;
}

/// One page of `GET /api/collections/{slug}` (spec P2.3): the cards plus
/// the collection's header block.
class ScreenCollectionPage {
  const ScreenCollectionPage({required this.items, required this.collection});

  factory ScreenCollectionPage.fromJson(Object? raw) {
    final json =
        raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
    final info = ScreenCollectionInfo.fromJson(json['collection']);
    // The items page parser keys the card type off `kind`; the collection
    // endpoint carries it in the `collection` block.
    final items = ScreenItemsPage.fromJson({
      ...json,
      'kind': info.kind,
      'title': info.name,
    });
    return ScreenCollectionPage(items: items, collection: info);
  }

  final ScreenItemsPage items;
  final ScreenCollectionInfo collection;
}

/// The `collection` block of the collections endpoint.
class ScreenCollectionInfo {
  const ScreenCollectionInfo({
    required this.slug,
    this.name,
    this.description,
    this.coverUrl,
    this.kind = 'stores',
  });

  factory ScreenCollectionInfo.fromJson(Object? raw) {
    final json = raw is Map ? raw : const {};
    String? text(Object? v) =>
        v is String && v.trim().isNotEmpty ? v.trim() : null;
    final kind = text(json['kind']);
    return ScreenCollectionInfo(
      slug: text(json['slug']) ?? '',
      name: text(json['name']),
      description: text(json['description']),
      coverUrl: text(json['cover_url']),
      kind: kind == 'products' ? 'products' : 'stores',
    );
  }

  final String slug;
  final String? name;
  final String? description;
  final String? coverUrl;

  /// `stores` or `products`.
  final String kind;
}

/// A screens request that failed. [statusCode] is null for network errors.
class ScreenLoadException implements Exception {
  const ScreenLoadException({this.statusCode, this.code, this.cause});

  final int? statusCode;

  /// The API's error `code` (`screen_not_found`, `section_not_found`, …).
  final String? code;
  final Object? cause;

  bool get notFound => statusCode == 404;

  /// 403 `preview_token_invalid`: the preview link expired or is for
  /// another screen.
  bool get previewInvalid => statusCode == 403;

  @override
  String toString() =>
      'ScreenLoadException(${statusCode ?? 'network'}${code == null ? '' : ' $code'}${cause == null ? '' : ': $cause'})';
}

/// Client for the Screen Builder public API (spec §6.1, §6.3, §6.4) with the
/// last-good-payload disk cache (spec §10).
///
/// Uses `package:http` directly rather than `ApiClient`: it needs the ETag /
/// `If-None-Match` / 304 round trip and the app-version/platform headers,
/// and must not get ApiClient's artificial local latency.
///
/// A preview repository ([ScreenRepository.preview], spec P2.9) sends a
/// `preview_token` (and `lang`) with every request and never reads or writes
/// the disk cache.
class ScreenRepository {
  ScreenRepository({
    http.Client? client,
    ScreenCache? cache,
    ScreenRequestContext Function()? context,
    String Function()? baseUrl,
    AssetBundle? bundle,
    DateTime Function()? now,
    this.timeout = const Duration(seconds: 15),
  })  : _client = client ?? newHttpClient(),
        _now = now ?? DateTime.now,
        _cache = cache ?? ScreenCache(),
        _context = context ?? ScreenRequestContext.current,
        _baseUrl = baseUrl ?? (() => ApiConfig.baseUrl),
        _bundle = bundle,
        previewToken = null,
        previewLanguage = null,
        _sendAuth = true;

  /// Device preview of a draft (spec P2.9). [baseUrl] is the API origin the
  /// link was checked against; the customer's bearer token is only sent
  /// when [sendAuth] (the origin is the app's own API).
  ScreenRepository.preview({
    required String token,
    required String Function() baseUrl,
    String? language,
    bool sendAuth = false,
    http.Client? client,
    ScreenRequestContext Function()? context,
    this.timeout = const Duration(seconds: 15),
  })  : _client = client ?? newHttpClient(),
        _now = DateTime.now,
        _cache = ScreenCache(),
        _context = context ?? ScreenRequestContext.current,
        _baseUrl = baseUrl,
        _bundle = null,
        previewToken = token,
        previewLanguage = language,
        _sendAuth = sendAuth;

  /// Set on a preview repository: sent as `preview_token` on every request.
  final String? previewToken;

  /// The preview link's `lang`, sent as `lang=` (the server otherwise
  /// follows the token's language).
  final String? previewLanguage;
  final bool _sendAuth;

  bool get isPreview => previewToken != null;

  /// The screen behind the shell's Offers tab (UI_UX_IMPROVEMENTS D3).
  static const offersKey = 'page.offers';

  /// Screens that ship a bundled default in `assets/screens/`.
  static const bundledKeys = {
    'home',
    'module.food',
    'module.grocery',
    'module.pharmacy',
    'module.shops',
    offersKey,
  };

  final http.Client _client;
  final DateTime Function() _now;
  final ScreenCache _cache;
  final ScreenRequestContext Function() _context;
  final String Function() _baseUrl;
  final AssetBundle? _bundle;
  final Duration timeout;

  ScreenCache get cache => _cache;

  /// The request context right now (zone, market, language, session).
  ScreenRequestContext get context => _context();

  Uri _uri(String path, [Map<String, String> query = const {}]) {
    final base = Uri.parse('${_baseUrl()}$path');
    return query.isEmpty ? base : base.replace(queryParameters: query);
  }

  static String _encodeKey(String key) => Uri.encodeComponent(key);

  // ── screen ──────────────────────────────────────────────────────────────

  /// The cached payload for [key] in the current context, or null.
  Future<ScreenSnapshot?> cached(String key) async {
    if (isPreview) return null;
    final entry = await _cache.read(_context().cacheKey(key));
    if (entry == null) return null;
    final payload = _parse(entry.body, receivedAt: entry.fetchedAt);
    if (payload == null) return null;
    return ScreenSnapshot(
      payload: payload,
      source: ScreenSource.cache,
      etag: entry.etag,
    );
  }

  /// The bundled default for [key], or null when none ships.
  ///
  /// Bundled JSON is language-neutral: any string value written as
  /// `@@name` is replaced with [strings]`[name]` (the app's localized copy),
  /// so the offline home tiles and headers follow the app language.
  Future<ScreenSnapshot?> bundled(
    String key, {
    Map<String, String> strings = const {},
  }) async {
    if (isPreview || !bundledKeys.contains(key)) return null;
    try {
      final body =
          await (_bundle ?? rootBundle).loadString('assets/screens/$key.json');
      final decoded = localizeBundled(jsonDecode(body), strings);
      final payload = ScreenPayload.fromJson(decoded);
      if (payload.screen.isEmpty) return null;
      return ScreenSnapshot(payload: payload, source: ScreenSource.bundled);
    } catch (error) {
      debugPrint('bundled screen $key missing: $error');
      return null;
    }
  }

  /// Replaces `@@name` string values in [json] with [strings]`[name]`
  /// (unknown names become null, so the widget's own fallback applies).
  static Object? localizeBundled(Object? json, Map<String, String> strings) {
    if (json is String && json.startsWith('@@')) {
      return strings[json.substring(2)];
    }
    if (json is List) {
      return [for (final item in json) localizeBundled(item, strings)];
    }
    if (json is Map) {
      return {
        for (final entry in json.entries)
          entry.key: localizeBundled(entry.value, strings),
      };
    }
    return json;
  }

  /// Revalidates [key] against the API: sends the cached ETag as
  /// `If-None-Match`; a 304 returns the cached payload untouched, a 200 is
  /// written to the cache and returned. Throws [ScreenLoadException].
  ///
  /// [force] skips `If-None-Match` — for personal data the ETag does not
  /// cover (a newly placed order's active_order card).
  Future<ScreenSnapshot> refresh(String key, {bool force = false}) async {
    final ctx = _context();
    final cacheKey = ctx.cacheKey(key);
    final entry = isPreview ? null : await _cache.read(cacheKey);
    final cachedPayload =
        entry == null ? null : _parse(entry.body, receivedAt: entry.fetchedAt);
    final etag = cachedPayload == null || force ? null : entry?.etag;

    final response = await _get(
      '/api/screens/${_encodeKey(key)}',
      ctx,
      extraHeaders: {if (etag != null) 'If-None-Match': etag},
    );

    if (response.statusCode == 304 && cachedPayload != null) {
      return ScreenSnapshot(
        payload: cachedPayload,
        source: ScreenSource.cache,
        etag: etag,
        notModified: true,
      );
    }
    if (response.statusCode == 200) {
      final fetchedAt = _now();
      final body = _body(response);
      final payload = _parse(body, receivedAt: fetchedAt);
      if (payload == null) {
        throw const ScreenLoadException(statusCode: 200, code: 'bad_payload');
      }
      final newTag = response.headers['etag'];
      // Preview payloads carry no ETag and are never cached (spec §6.1).
      if (!payload.preview && !isPreview) {
        await _cache.write(
          cacheKey,
          CachedScreen(
            body: body,
            etag: newTag,
            savedAt: fetchedAt,
            fetchedAt: fetchedAt,
          ),
        );
      }
      return ScreenSnapshot(
        payload: payload,
        source: ScreenSource.network,
        etag: newTag,
      );
    }
    throw _failure(response);
  }

  // ── sections ────────────────────────────────────────────────────────────

  /// One lazy section (§6.3). Null for 204 (resolves empty), 404 (no longer
  /// on the screen) or any failure — the view then drops it.
  Future<ResolvedSection?> loadSection(String key, String uid) async {
    try {
      final response = await _get(
        '/api/screens/${_encodeKey(key)}/sections/${Uri.encodeComponent(uid)}',
        _context(),
      );
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(_body(response));
      final data = decoded is Map ? decoded['data'] : null;
      if (data is! Map) return null;
      return ResolvedSection.fromJson(Map<String, dynamic>.from(data),
          screen: key);
    } catch (error) {
      debugPrint('screen section $key/$uid failed: $error');
      return null;
    }
  }

  /// One "See all" / pagination page (§6.4). [chip] is one store chip key
  /// or several comma-separated. Null on failure.
  Future<ScreenItemsPage?> loadItems(
    String key,
    String uid, {
    int page = 1,
    String? chip,
    int? perPage,
  }) async {
    try {
      final ctx = _context();
      final response = await _get(
        '/api/screens/${_encodeKey(key)}/sections/${Uri.encodeComponent(uid)}/items',
        ctx,
        query: {
          'page': '$page',
          if (perPage != null) 'per_page': '$perPage',
          if (chip != null && chip.isNotEmpty) 'chip': chip,
        },
      );
      if (response.statusCode != 200) return null;
      return ScreenItemsPage.fromJson(jsonDecode(_body(response)));
    } catch (error) {
      debugPrint('screen items $key/$uid p$page failed: $error');
      return null;
    }
  }

  // ── collections (P2.3) ──────────────────────────────────────────────────

  /// One page of a collection list. [chip] (stores only) is one chip key or
  /// several comma-separated. Throws [ScreenLoadException] (404 when the
  /// collection is missing or inactive).
  Future<ScreenCollectionPage> loadCollection(
    String slug, {
    int page = 1,
    String? chip,
    int? perPage,
  }) async {
    final response = await _get(
      '/api/collections/${Uri.encodeComponent(slug)}',
      _context(),
      query: {
        'page': '$page',
        if (perPage != null) 'per_page': '$perPage',
        if (chip != null && chip.isNotEmpty) 'chip': chip,
      },
    );
    if (response.statusCode != 200) throw _failure(response);
    try {
      return ScreenCollectionPage.fromJson(jsonDecode(_body(response)));
    } catch (error) {
      throw ScreenLoadException(
          statusCode: 200, code: 'bad_payload', cause: error);
    }
  }

  // ── plumbing ────────────────────────────────────────────────────────────

  Future<http.Response> _get(
    String path,
    ScreenRequestContext ctx, {
    Map<String, String> query = const {},
    Map<String, String> extraHeaders = const {},
  }) async {
    final headers = {...ctx.headers, ...extraHeaders};
    if (!_sendAuth) headers.remove('Authorization');
    try {
      return await _client
          .get(
            _uri(path, {
              ...ctx.query,
              ...query,
              if (previewToken != null) 'preview_token': previewToken!,
              if (previewLanguage != null) 'lang': previewLanguage!,
            }),
            headers: headers,
          )
          .timeout(timeout);
    } catch (error) {
      throw ScreenLoadException(cause: error);
    }
  }

  /// The API always answers UTF-8 JSON; decode it as such whatever the
  /// Content-Type says (http falls back to latin1 without a charset).
  static String _body(http.Response response) =>
      utf8.decode(response.bodyBytes, allowMalformed: true);

  static ScreenLoadException _failure(http.Response response) {
    String? code;
    try {
      final decoded = jsonDecode(_body(response));
      if (decoded is Map && decoded['code'] is String) {
        code = decoded['code'] as String;
      }
    } catch (_) {}
    return ScreenLoadException(statusCode: response.statusCode, code: code);
  }

  /// [receivedAt] is when [body] came from the server (countdown clock
  /// offset, spec P2.10); null = now.
  static ScreenPayload? _parse(String body, {DateTime? receivedAt}) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is! Map) return null;
      final payload = ScreenPayload.fromJson(decoded, receivedAt: receivedAt);
      return payload.screen.isEmpty && payload.sections.isEmpty
          ? null
          : payload;
    } catch (_) {
      return null;
    }
  }
}
