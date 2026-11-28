import 'dart:io';

/// Remembers 429 answers so a screen that polls, or a user tapping again,
/// doesn't keep hitting an endpoint before the server's `Retry-After` has
/// passed. Keyed by method + path (no query string); a blocked request fails
/// locally with the same server message instead of going out.
///
/// Nothing is ever retried automatically.
class RateLimitGate {
  RateLimitGate({DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  /// Upper bound on how long one 429 blocks a route locally, so a bad clock
  /// or header can't lock a feature for hours; the server still decides.
  static const maxBlock = Duration(minutes: 2);

  final DateTime Function() _now;
  final Map<String, ({DateTime until, String body})> _blocked = {};

  static String keyFor(String method, String path) =>
      '${method.toUpperCase()} ${path.split('?').first}';

  /// The remaining wait and the original 429 body when [key] is blocked.
  ({Duration wait, String body})? blocked(String key) {
    final entry = _blocked[key];
    if (entry == null) return null;
    final wait = entry.until.difference(_now());
    if (wait <= Duration.zero) {
      _blocked.remove(key);
      return null;
    }
    return (wait: wait, body: entry.body);
  }

  /// Records a 429 for [key]. Without a usable `Retry-After` nothing is
  /// blocked — the next attempt goes to the server as usual.
  void record(String key, Duration? retryAfter, String body) {
    if (retryAfter == null || retryAfter <= Duration.zero) return;
    final wait = retryAfter > maxBlock ? maxBlock : retryAfter;
    _blocked[key] = (until: _now().add(wait), body: body);
  }

  void clear() => _blocked.clear();

  /// `Retry-After` is either delta-seconds or an HTTP date.
  static Duration? parseRetryAfter(String? header, {DateTime? now}) {
    final value = header?.trim();
    if (value == null || value.isEmpty) return null;
    final seconds = int.tryParse(value);
    if (seconds != null) return seconds > 0 ? Duration(seconds: seconds) : null;
    try {
      final at = HttpDate.parse(value);
      final wait = at.difference(now ?? DateTime.now());
      return wait > Duration.zero ? wait : null;
    } catch (_) {
      return null;
    }
  }
}
