import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../i18n/l10n.dart';
import 'api_exception.dart';
import 'api_logger.dart';
import 'connection_status.dart';
import 'http_client.dart';
import 'rate_limit_gate.dart';
import 'token_renewal.dart';

/// Shared JSON/text/multipart client.
///
/// Every outgoing request is logged centrally in debug mode. To include the
/// originating controller and method, wrap the controller action with
/// [ApiLogContext.run].
class ApiClient {
  ApiClient({http.Client? client, String? token})
      : _client = client ?? newHttpClient() {
    if (token != null) {
      setToken(token);
    }
  }

  /// Local backends respond so fast that loading UI never paints.
  static const _localMinLatency = Duration(seconds: 1);

  /// Tests turn the artificial local latency off.
  @visibleForTesting
  static bool simulateLocalLatency = true;

  /// How long one request may take before it is abandoned, so a stalled
  /// network never leaves a spinner (Place order, Pay) turning forever.
  /// Uploads get longer: a photo on a slow connection is legitimately slow.
  static Duration requestTimeout = const Duration(seconds: 25);
  static Duration uploadTimeout = const Duration(seconds: 90);

  final http.Client _client;
  String? _token;

  void setToken(String? token) => _token = token;

  /// Called once when an authenticated request comes back 401 — the server
  /// no longer accepts the stored token. Wired in AppBinding to clear the
  /// session and send the customer back to sign-in.
  ///
  /// Not fired for the auth endpoints themselves (sign-in, `/me`, logout):
  /// those already handle their own 401s, and reacting there would loop.
  static Future<void> Function()? onUnauthorized;

  static bool _handlingUnauthorized = false;

  static bool _isAuthEndpoint(String path) => path.startsWith('/api/auth/');

  /// Renews an expired token after a 401 and retries the request once (see
  /// [TokenRenewal]). Installed in AppBinding; null means "no renewal", i.e.
  /// straight to [onUnauthorized].
  static TokenRenewal? tokenRenewal;

  /// Calls that never renew: the renewal call itself, sign-out, and the push
  /// token calls made during sign-in / sign-out.
  static const _noRenewalPaths = {
    '/api/auth/firebase',
    '/api/auth/logout',
    _pushTokenPath,
  };

  /// Renewal re-registers the push token itself; renewing on this call too
  /// could chain renewals if the server kept rejecting fresh tokens.
  static const _pushTokenPath = '/api/devices/fcm-token';

  /// Shared across clients: a 429 blocks that route app-wide until its
  /// `Retry-After` has passed.
  static final RateLimitGate rateLimits = RateLimitGate();

  void _reportUnauthorized(String path, bool auth) {
    // The push-token call is excluded too: it runs at app start, before any
    // other request, and is never renewed (see [_noRenewalPaths]). The next
    // real request renews the token, and renewal re-registers the device.
    if (!auth ||
        _token == null ||
        _isAuthEndpoint(path) ||
        path == _pushTokenPath) {
      return;
    }
    final handler = onUnauthorized;
    if (handler == null || _handlingUnauthorized) return;
    _handlingUnauthorized = true;
    handler().catchError((Object error) {
      debugPrint('unauthorized handler failed: $error');
    }).whenComplete(() => _handlingUnauthorized = false);
  }

  /// The app's current language, so the server answers with translated
  /// status labels and validation messages.
  static String get _languageCode => Get.locale?.languageCode ?? 'en';

  /// Loopback / emulator hosts used during local development.
  static bool get _isLocalBase {
    final host = Uri.parse(ApiConfig.baseUrl).host;
    return host == '127.0.0.1' || host == 'localhost' || host == '10.0.2.2';
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = Uri.parse('${ApiConfig.baseUrl}$path');
    if (query == null || query.isEmpty) return base;
    return base.replace(queryParameters: query);
  }

  Map<String, String> _headers({bool auth = false}) => {
        'Accept': 'application/json',
        'Accept-Language': _languageCode,
        'Content-Type': 'application/json',
        if (auth && _token != null) 'Authorization': 'Bearer $_token',
      };

  /// Ensures local calls take at least [_localMinLatency] so shimmers can show.
  Future<T> _withLocalLatency<T>(Future<T> future) async {
    if (!simulateLocalLatency || !_isLocalBase) return future;

    final started = DateTime.now();
    try {
      return await future;
    } finally {
      final elapsed = DateTime.now().difference(started);
      if (elapsed < _localMinLatency) {
        await Future<void>.delayed(_localMinLatency - elapsed);
      }
    }
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) {
    final uri = _uri(path);
    final payload = body ?? <String, dynamic>{};
    return _send(
      'POST',
      path,
      auth,
      () => _client.post(
        uri,
        headers: _headers(auth: auth),
        body: jsonEncode(payload),
      ),
      uri: uri,
      headers: () => _headers(auth: auth),
      requestBody: payload,
    );
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) {
    final uri = _uri(path);
    final payload = body ?? <String, dynamic>{};
    return _send(
      'PUT',
      path,
      auth,
      () => _client.put(
        uri,
        headers: _headers(auth: auth),
        body: jsonEncode(payload),
      ),
      uri: uri,
      headers: () => _headers(auth: auth),
      requestBody: payload,
    );
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) {
    final uri = _uri(path);
    final payload = body ?? <String, dynamic>{};
    return _send(
      'PATCH',
      path,
      auth,
      () => _client.patch(
        uri,
        headers: _headers(auth: auth),
        body: jsonEncode(payload),
      ),
      uri: uri,
      headers: () => _headers(auth: auth),
      requestBody: payload,
    );
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
    bool auth = false,
  }) {
    final uri = _uri(path, query);
    return _send(
      'GET',
      path,
      auth,
      () => _client.get(uri, headers: _headers(auth: auth)),
      uri: uri,
      headers: () => _headers(auth: auth),
    );
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    bool auth = false,
  }) {
    final uri = _uri(path, query);
    return _send(
      'DELETE',
      path,
      auth,
      () => _client.delete(
        uri,
        headers: _headers(auth: auth),
        body: body == null || body.isEmpty ? null : jsonEncode(body),
      ),
      uri: uri,
      headers: () => _headers(auth: auth),
      requestBody: body,
    );
  }

  /// Uploads a file (prescription photo/PDF, doctor document, lab report) to
  /// `/api/uploads` and returns the public URL — the single multipart path
  /// every pharmacy-vertical upload flow reuses, rather than each feature
  /// hand-rolling its own [http.MultipartRequest].
  Future<String> uploadFile(
    Uint8List bytes,
    String filename,
    String folder,
  ) async {
    final uri = _uri('/api/uploads');
    Map<String, String> uploadHeaders() =>
        _headers(auth: true)..remove('Content-Type');

    // Built per attempt: a multipart request can only be sent once, and a
    // retry after token renewal needs the new Authorization header.
    final decoded = await _send(
      'POST',
      '/api/uploads',
      true,
      () async {
        final request = http.MultipartRequest('POST', uri)
          ..headers.addAll(uploadHeaders())
          ..fields['folder'] = folder
          ..files.add(http.MultipartFile.fromBytes(
            'file',
            bytes,
            filename: filename,
          ));
        final streamed = await _client.send(request);
        return http.Response.fromStream(streamed);
      },
      uri: uri,
      headers: uploadHeaders,
      requestBody: {
        'folder': folder,
        'filename': filename,
        'file_size_bytes': bytes.length,
        'content_type': 'multipart/form-data',
      },
    );
    final data = decoded['data'] as Map<String, dynamic>;
    return data['url'] as String;
  }

  /// Like [uploadFile] but returns the stable stored `path` (what private
  /// uploads such as prescriptions must send back) alongside the signed
  /// `url`, which expires and is only for showing the file.
  Future<({String path, String url})> uploadPrivateFile(
    Uint8List bytes,
    String filename,
    String folder,
  ) async {
    final uri = _uri('/api/uploads');
    Map<String, String> uploadHeaders() =>
        _headers(auth: true)..remove('Content-Type');

    final decoded = await _send(
      'POST',
      '/api/uploads',
      true,
      () async {
        final request = http.MultipartRequest('POST', uri)
          ..headers.addAll(uploadHeaders())
          ..fields['folder'] = folder
          ..files.add(http.MultipartFile.fromBytes(
            'file',
            bytes,
            filename: filename,
          ));
        final streamed = await _client.send(request);
        return http.Response.fromStream(streamed);
      },
      uri: uri,
      headers: uploadHeaders,
      requestBody: {
        'folder': folder,
        'filename': filename,
        'file_size_bytes': bytes.length,
        'content_type': 'multipart/form-data',
      },
    );
    final data = Map<String, dynamic>.from(decoded['data'] as Map);
    final url = data['url'] as String? ?? '';
    return (path: data['path'] as String? ?? url, url: url);
  }

  /// One request through the shared pipeline: local rate-limit gate,
  /// token renewal + one retry on 401, 429 bookkeeping, then decode.
  /// [send] must build a fresh request each call (headers read the current
  /// token). Request metadata is passed separately for safe logging.
  Future<Map<String, dynamic>> _send(
    String method,
    String path,
    bool auth,
    Future<http.Response> Function() send, {
    required Uri uri,
    required Map<String, String> Function() headers,
    Object? requestBody,
  }) {
    return _withLocalLatency(() async {
      final response = await _exchange(
        method,
        path,
        auth,
        send,
        uri: uri,
        headers: headers,
        requestBody: requestBody,
      );
      return _decode(response, path, auth);
    }());
  }

  /// A non-JSON GET (a printable receipt page) through the same pipeline;
  /// returns the body. Failures throw [ApiException] like every other call.
  Future<String> getText(String path, {bool auth = false}) {
    final uri = _uri(path);
    Map<String, String> textHeaders() =>
        _headers(auth: auth)..['Accept'] = 'text/html';

    return _withLocalLatency(() async {
      final response = await _exchange(
        'GET',
        path,
        auth,
        () => _client.get(uri, headers: textHeaders()),
        uri: uri,
        headers: textHeaders,
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.body;
      }
      _decode(response, path, auth);
      return '';
    }());
  }

  /// Gate, send, renew-and-retry once on 401, record a 429 — the raw response
  /// is logged before decoding so both successful and failed HTTP responses
  /// are visible in the Debug Console / Logcat.
  Future<http.Response> _exchange(
    String method,
    String path,
    bool auth,
    Future<http.Response> Function() send, {
    required Uri uri,
    required Map<String, String> Function() headers,
    Object? requestBody,
  }) async {
    final gateKey = RateLimitGate.keyFor(method, path);
    final blocked = rateLimits.blocked(gateKey);
    if (blocked != null) {
      ApiLogger.locallyRateLimited(
        method: method,
        uri: uri,
        wait: blocked.wait,
      );
      throw ApiException.fromResponse(
        429,
        blocked.body,
        retryAfter: blocked.wait,
      );
    }

    final sentToken = auth ? _token : null;
    var response = await _timed(
      method,
      path,
      uri: uri,
      headers: headers,
      requestBody: requestBody,
      send: send,
      attempt: 1,
    );

    if (response.statusCode == 401 && sentToken != null) {
      final fresh = await _renewAfterUnauthorized(path, sentToken, response);
      if (fresh != null) {
        setToken(fresh);
        // Exactly one retry. If it 401s again, _decode signs out.
        response = await _timed(
          method,
          path,
          uri: uri,
          headers: headers,
          requestBody: requestBody,
          send: send,
          attempt: 2,
        );
      }
    }

    if (response.statusCode == 429) {
      rateLimits.record(
        gateKey,
        RateLimitGate.parseRetryAfter(response.headers['retry-after']),
        response.body,
      );
    }

    return response;
  }

  /// [send] under [requestTimeout] (or [uploadTimeout]). Logs the outgoing
  /// request immediately before it is sent, and logs the response or network
  /// failure with its duration. No request/response logging is done in release.
  Future<http.Response> _timed(
    String method,
    String path, {
    required Uri uri,
    required Map<String, String> Function() headers,
    Object? requestBody,
    required Future<http.Response> Function() send,
    int attempt = 1,
  }) async {
    final limit = path == '/api/uploads' ? uploadTimeout : requestTimeout;
    final stopwatch = Stopwatch()..start();
    final requestHeaders = headers();

    ApiLogger.request(
      method: method,
      uri: uri,
      headers: requestHeaders,
      body: requestBody,
      attempt: attempt,
    );

    try {
      final response = await send().timeout(limit);
      stopwatch.stop();
      ConnectionStatus.offline.value = false;
      ApiLogger.response(
        method: method,
        uri: uri,
        response: response,
        duration: stopwatch.elapsed,
        attempt: attempt,
      );
      return response;
    } on Object catch (error, stackTrace) {
      stopwatch.stop();

      if (error is SocketException ||
          error is HandshakeException ||
          error is http.ClientException ||
          error is TimeoutException) {
        ConnectionStatus.offline.value = true;
      }

      if (error is TimeoutException) {
        final timeoutError = ApiException(
          method == 'GET' ? l10n.errorRequestTimeout : l10n.errorWriteTimeout,
          code: 'timeout',
        );
        ApiLogger.failure(
          method: method,
          uri: uri,
          error: timeoutError,
          stackTrace: stackTrace,
          duration: stopwatch.elapsed,
          attempt: attempt,
        );
        throw timeoutError;
      }

      ApiLogger.failure(
        method: method,
        uri: uri,
        error: error,
        stackTrace: stackTrace,
        duration: stopwatch.elapsed,
        attempt: attempt,
      );
      rethrow;
    }
  }

  /// A token to retry with, or null to fall through to the usual 401
  /// handling (sign-out). When renewal is deferred (offline, throttled,
  /// server error, or the 401 belongs to a session that has since been
  /// replaced) the session is kept and the reason is thrown instead.
  Future<String?> _renewAfterUnauthorized(
    String path,
    String sentToken,
    http.Response response,
  ) async {
    final renewal = tokenRenewal;
    if (renewal == null || _noRenewalPaths.contains(path)) return null;
    try {
      return await renewal.renewFor(sentToken);
    } on TokenRenewalDeferred catch (deferred) {
      final cause = deferred.cause;
      if (cause is ApiException ||
          cause is SocketException ||
          cause is TimeoutException ||
          cause is http.ClientException) {
        rethrow;
      }
      throw ApiException.fromResponse(response.statusCode, response.body);
    }
  }

  Map<String, dynamic> _decode(http.Response response, String path, bool auth) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return {};
      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic> ? decoded : {};
    }

    if (response.statusCode == 401) _reportUnauthorized(path, auth);

    throw ApiException.fromResponse(
      response.statusCode,
      response.body,
      retryAfter: response.statusCode == 429
          ? RateLimitGate.parseRetryAfter(response.headers['retry-after'])
          : null,
    );
  }
}
