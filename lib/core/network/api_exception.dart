import 'dart:convert';

import '../i18n/l10n.dart';

class ApiException implements Exception {
  const ApiException(this.message,
      {this.statusCode,
      this.fieldErrors,
      this.retryAfter,
      this.code,
      this.data = const {}});

  final String message;
  final int? statusCode;
  final Map<String, List<String>>? fieldErrors;

  /// Machine-readable reason from the server (`account_banned`,
  /// `wrong_role`, `phone_in_use`, `email_in_use`, `deletion_blocked`…).
  /// Branch on this, never on [message].
  final String? code;

  /// The decoded error body, for fields next to [code] (`blockers`,
  /// `wallet`, `account_role`…).
  final Map<String, dynamic> data;

  /// From a 429's `Retry-After`: how long before trying again makes sense.
  final Duration? retryAfter;

  /// The server throttled the request. [message] is its (Accept-Language
  /// localised) explanation — show it; this is never a reason to sign out.
  bool get isRateLimited => statusCode == 429;

  factory ApiException.fromResponse(int statusCode, String body,
      {Duration? retryAfter}) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final errors = decoded['errors'];
        Map<String, List<String>>? fieldErrors;
        if (errors is Map) {
          fieldErrors = errors.map(
            (key, value) => MapEntry(
              key.toString(),
              (value as List).map((e) => e.toString()).toList(),
            ),
          );
        }

        final message = decoded['message']?.toString() ??
            fieldErrors?.values.firstOrNull?.firstOrNull ??
            (statusCode == 429
                ? l10n.authErrorTooManyAttempts
                : l10n.errorRequestFailed);

        final code = decoded['code']?.toString().trim();
        return ApiException(message,
            statusCode: statusCode,
            fieldErrors: fieldErrors,
            retryAfter: retryAfter,
            code: code == null || code.isEmpty ? null : code,
            data: decoded);
      }
    } catch (_) {
      // Fall through to generic message.
    }

    return ApiException(
        statusCode == 429
            ? l10n.authErrorTooManyAttempts
            : l10n.errorRequestFailedWithCode(statusCode),
        statusCode: statusCode,
        retryAfter: retryAfter);
  }

  @override
  String toString() => message;
}
