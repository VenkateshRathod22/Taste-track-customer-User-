import 'dart:async';

import 'package:flutter/foundation.dart';

/// Thrown by a [TokenRenewer] when renewal couldn't be settled right now:
/// offline, a 5xx or 429 from the sign-in endpoint, a Firebase network error.
/// The session is kept and [cause] is surfaced instead of the 401; the next
/// authenticated request simply tries again.
class TokenRenewalDeferred implements Exception {
  const TokenRenewalDeferred(this.cause);

  final Object cause;

  @override
  String toString() => 'TokenRenewalDeferred($cause)';
}

/// Cause of a [TokenRenewalDeferred] when the 401 answers a request made
/// with a token that has since been replaced by a sign-in or sign-out (not
/// by renewal). It is neither renewed nor retried — retrying could act for a
/// different account — and nobody is signed out.
class StaleSessionToken implements Exception {
  const StaleSessionToken();

  @override
  String toString() => 'StaleSessionToken';
}

/// Trades the session behind [staleToken] for a new API token. Returns the
/// new token, or null when the session can't be renewed (no Firebase user,
/// Firebase or the server refused) — the caller then signs the user out.
/// Throws [TokenRenewalDeferred] when the answer isn't known yet.
typedef TokenRenewer = Future<String?> Function(String staleToken);

/// Silent API-token renewal after a 401, shared by every `ApiClient`.
///
/// * Single-flight: concurrent 401s all wait for the same renewal.
/// * A 401 for a token that renewal has already replaced resolves to the
///   current token straight away, without renewing again. A token replaced
///   any other way (sign-out, a new sign-in) is not retried at all.
/// * A token whose renewal was refused is never renewed a second time, so a
///   burst of late 401s while the session is torn down can't start new
///   renewals (or sign the user back in behind the logout).
class TokenRenewal {
  TokenRenewal({
    required TokenRenewer renew,
    required String? Function() currentToken,
  })  : _renew = renew,
        _currentToken = currentToken;

  final TokenRenewer _renew;
  final String? Function() _currentToken;

  Future<String?>? _inFlight;
  String? _inFlightFor;
  String? _refused;

  /// stale → fresh for every renewal so far, so a late 401 can tell "renewed
  /// since" apart from "a different session since".
  final Map<String, String> _replacedBy = {};

  /// How many renewals actually ran (not joined or short-circuited).
  @visibleForTesting
  int renewals = 0;

  /// A token to retry the request with, or null to sign out. Throws
  /// [TokenRenewalDeferred] when renewal couldn't be settled.
  Future<String?> renewFor(String staleToken) {
    final inFlight = _inFlight;
    if (inFlight != null && staleToken == _inFlightFor) return inFlight;

    final current = _currentToken();
    // Signed out meanwhile: nothing to renew; the 401 handler no-ops.
    if (current == null) return Future<String?>.value(null);
    if (current != staleToken) {
      if (_renewedInto(staleToken, current)) {
        return Future<String?>.value(current);
      }
      return Future<String?>.error(
          const TokenRenewalDeferred(StaleSessionToken()));
    }
    if (staleToken == _refused) return Future<String?>.value(null);
    if (inFlight != null) return inFlight;

    final completer = Completer<String?>();
    _inFlight = completer.future;
    _inFlightFor = staleToken;
    renewals++;
    () async {
      try {
        final fresh = await _renew(staleToken);
        if (fresh == null || fresh.isEmpty) {
          _refused = staleToken;
          completer.complete(null);
        } else {
          _replacedBy[staleToken] = fresh;
          completer.complete(fresh);
        }
      } on TokenRenewalDeferred catch (error, stack) {
        completer.completeError(error, stack);
      } catch (error) {
        // Anything the renewer didn't classify counts as a refusal: better
        // a clean sign-in than a session stuck on a dead token.
        debugPrint('token renewal failed: $error');
        _refused = staleToken;
        completer.complete(null);
      } finally {
        _inFlight = null;
        _inFlightFor = null;
      }
    }();
    return completer.future;
  }

  bool _renewedInto(String stale, String current) {
    var token = stale;
    for (var hops = 0; hops < 16; hops++) {
      final next = _replacedBy[token];
      if (next == null) return false;
      if (next == current) return true;
      token = next;
    }
    return false;
  }
}
