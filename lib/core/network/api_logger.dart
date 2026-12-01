import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Associates an API request with the controller action that initiated it.
///
/// ApiClient cannot reliably infer a controller method from the call stack,
/// especially across async gaps. Wrap the controller action with [run] so the
/// context follows its async work into repositories and ApiClient.
class ApiLogContext {
  ApiLogContext._();

  static final Object _zoneKey = Object();

  static ({String controller, String method})? get current {
    final value = Zone.current[_zoneKey];
    if (value is! Map) return null;

    final controller = value['controller'];
    final method = value['method'];
    if (controller is! String || method is! String) return null;
    return (controller: controller, method: method);
  }

  /// Runs [action] with controller/method metadata attached to the current
  /// asynchronous Zone. API log entries created anywhere in this async chain
  /// will include the same caller metadata.
  static Future<T> run<T>({
    required String controller,
    required String method,
    required Future<T> Function() action,
  }) {
    return runZoned<Future<T>>(
      action,
      zoneValues: {
        _zoneKey: <String, String>{
          'controller': controller,
          'method': method,
        },
      },
    );
  }
}

/// Centralized, debug-only HTTP logging for ApiClient.
///
/// Sensitive values (auth tokens, OTPs, contact details, payment details, etc.)
/// are redacted before anything is written to the device log.
class ApiLogger {
  ApiLogger._();

  /// Logging is enabled automatically in debug/profile? No: debug only.
  /// Set this to false locally when you do not need request traces.
  static bool enabled = kDebugMode;

  static const int _maxBodyChars = 12000;

  static String _callerLabel() {
    final context = ApiLogContext.current;
    if (context == null)
      return 'Caller: unknown (wrap controller action with ApiLogContext.run)';
    return 'Controller: ${context.controller} | Method: ${context.method}';
  }

  static void request({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    Object? body,
    int attempt = 1,
  }) {
    if (!enabled) return;

    final message = <String>[
      '┌──────────────── API REQUEST ────────────────',
      '│ $method ${_safeUri(uri)}',
      '│ ${_callerLabel()}',
      '│ Attempt: $attempt',
      '│ Headers: ${_pretty(_sanitize(headers))}',
      '│ Request body: ${_pretty(_sanitize(body))}',
      '└─────────────────────────────────────────────',
    ].join('\n');

    developer.log(message, name: 'API', level: 800);
  }

  static void response({
    required String method,
    required Uri uri,
    required http.Response response,
    required Duration duration,
    int attempt = 1,
  }) {
    if (!enabled) return;

    final responseBody = _decodeForLogging(response.body);
    final message = <String>[
      '┌─────────────── API RESPONSE ────────────────',
      '│ $method ${_safeUri(uri)}',
      '│ ${_callerLabel()}',
      '│ Attempt: $attempt',
      '│ Status: ${response.statusCode}',
      '│ Duration: ${duration.inMilliseconds} ms',
      '│ Headers: ${_pretty(_sanitize(response.headers))}',
      '│ Response body: ${_pretty(_sanitize(responseBody))}',
      '└─────────────────────────────────────────────',
    ].join('\n');

    developer.log(
      message,
      name: 'API',
      level: response.statusCode >= 400 ? 1000 : 800,
    );
  }

  static void failure({
    required String method,
    required Uri uri,
    required Object error,
    required StackTrace stackTrace,
    required Duration duration,
    int attempt = 1,
  }) {
    if (!enabled) return;

    developer.log(
      '┌─────────────── API NETWORK ERROR ───────────\n'
      '│ $method ${_safeUri(uri)}\n'
      '│ ${_callerLabel()}\n'
      '│ Attempt: $attempt\n'
      '│ Duration: ${duration.inMilliseconds} ms\n'
      '│ Error: $error\n'
      '└────────────────────────────────────────────',
      name: 'API',
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void locallyRateLimited({
    required String method,
    required Uri uri,
    required Duration wait,
  }) {
    if (!enabled) return;
    developer.log(
      'LOCAL RATE-LIMIT BLOCK\n'
      '$method ${_safeUri(uri)}\n'
      '${_callerLabel()}\n'
      'Retry after: ${wait.inSeconds}s (request was not sent)',
      name: 'API',
      level: 900,
    );
  }

  static Uri _safeUri(Uri uri) {
    if (uri.queryParameters.isEmpty) return uri;

    final safeQuery = <String, String>{};
    uri.queryParameters.forEach((key, value) {
      safeQuery[key] = _isSensitiveKey(key) ? '[REDACTED]' : value;
    });
    return uri.replace(queryParameters: safeQuery);
  }

  static Object? _decodeForLogging(String body) {
    if (body.isEmpty) return '(empty)';
    try {
      return jsonDecode(body);
    } on FormatException {
      return body;
    }
  }

  static Object? _sanitize(Object? value) {
    if (value is Map) {
      final result = <String, Object?>{};
      value.forEach((key, item) {
        final name = key.toString();
        result[name] = _isSensitiveKey(name) ? '[REDACTED]' : _sanitize(item);
      });
      return result;
    }

    if (value is Iterable) {
      return value.map(_sanitize).toList(growable: false);
    }

    return value;
  }

  static bool _isSensitiveKey(String key) {
    final normalized = key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    const sensitiveParts = <String>[
      'authorization',
      'token',
      'password',
      'secret',
      'otp',
      'verificationid',
      'verificationcode',
      'smscode',
      'phonenumber',
      'phone',
      'mobile',
      'email',
      'cookie',
      'xposstaff',
      'fcmtoken',
      'devicetoken',
      'accountnumber',
      'routingnumber',
      'cardnumber',
      'cvv',
      'upiid',
      'privatekey',
      'clientsecret',
    ];

    return sensitiveParts.any(normalized.contains);
  }

  static String _pretty(Object? value) {
    if (value == null) return '(none)';

    String text;
    if (value is String) {
      text = value;
    } else {
      try {
        text = const JsonEncoder.withIndent('  ').convert(value);
      } on Object {
        text = value.toString();
      }
    }

    if (text.length <= _maxBodyChars) return text;
    return '${text.substring(0, _maxBodyChars)}\n... [truncated; ${text.length} characters total]';
  }
}
