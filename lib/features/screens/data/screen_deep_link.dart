import 'dart:async';
import 'dart:io' show InternetAddress, InternetAddressType;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

/// A parsed `rapidmart://screen-preview?screen=&token=&api=&lang=` link
/// (spec P2.9): open [screen]'s draft in preview mode.
@immutable
class ScreenPreviewLink {
  const ScreenPreviewLink({
    required this.screen,
    required this.token,
    required this.apiBase,
    this.language,
    this.sendAuth = false,
  });

  /// Screen key (`home`, `module.food`, `page.white-friday`, …).
  final String screen;

  /// The preview token, sent as `preview_token`.
  final String token;

  /// API base URL the preview is fetched from (the link's `api` once it
  /// passed the allowlist, else the app's own API).
  final String apiBase;

  /// `lang` of the link (`en`, `ar`, …), or null to let the token decide.
  final String? language;

  /// True when [apiBase] is the app's own API: only then is the signed-in
  /// customer's bearer token sent along.
  final bool sendAuth;

  @override
  bool operator ==(Object other) =>
      other is ScreenPreviewLink &&
      other.screen == screen &&
      other.token == token &&
      other.apiBase == apiBase &&
      other.language == language &&
      other.sendAuth == sendAuth;

  @override
  int get hashCode => Object.hash(screen, token, apiBase, language, sendAuth);

  @override
  String toString() => 'ScreenPreviewLink($screen @ $apiBase)';
}

/// Parses the app's custom-scheme deep links. Only `screen-preview` is
/// known; anything else (or anything malformed / pointing at a host outside
/// the allowlist) is ignored.
abstract final class ScreenDeepLinks {
  static const scheme = 'rapidmart';
  static const previewRoute = 'screen-preview';

  static final _screenKey =
      RegExp(r'^[a-z][a-z0-9_-]*(\.[A-Za-z0-9][A-Za-z0-9_-]*)?$');
  static final _token = RegExp(r'^[A-Za-z0-9._~-]{8,512}$');
  static final _language = RegExp(r'^[a-z]{2}$');

  /// The preview link in [uri], or null when [uri] is not a valid,
  /// allowed `rapidmart://screen-preview` link.
  ///
  /// `api` is honoured only when it is [appApiBase]'s origin or a
  /// localhost / private-LAN host (dev machines on the office Wi-Fi);
  /// a link naming any other host is ignored outright, so a crafted QR code
  /// can't point the app at someone else's server.
  static ScreenPreviewLink? parsePreview(Uri uri,
      {required String appApiBase}) {
    if (uri.scheme.toLowerCase() != scheme) return null;
    final route = uri.host.isNotEmpty
        ? uri.host.toLowerCase()
        : uri.path.replaceAll(RegExp(r'^/+|/+$'), '').toLowerCase();
    if (route != previewRoute) return null;

    final query = uri.queryParameters;
    final screen = query['screen']?.trim() ?? '';
    final token = query['token']?.trim() ?? '';
    if (screen.length > 120 || !_screenKey.hasMatch(screen)) return null;
    if (!_token.hasMatch(token)) return null;

    final lang = query['lang']?.trim().toLowerCase();
    final language = lang != null && _language.hasMatch(lang) ? lang : null;

    final appBase = _trimBase(appApiBase);
    final api = query['api']?.trim();
    if (api == null || api.isEmpty) {
      return ScreenPreviewLink(
        screen: screen,
        token: token,
        apiBase: appBase,
        language: language,
        sendAuth: true,
      );
    }
    final apiUri = Uri.tryParse(api);
    if (apiUri == null || !isAllowedApi(apiUri, appApiBase: appApiBase)) {
      return null;
    }
    final base =
        _trimBase('${apiUri.scheme}://${apiUri.authority}${apiUri.path}');
    return ScreenPreviewLink(
      screen: screen,
      token: token,
      apiBase: base,
      language: language,
      sendAuth: _sameOrigin(apiUri, Uri.tryParse(appApiBase)),
    );
  }

  /// The allowlist for a preview link's `api` origin.
  static bool isAllowedApi(Uri api, {required String appApiBase}) {
    if (api.scheme != 'http' && api.scheme != 'https') return false;
    if (api.host.isEmpty || api.userInfo.isNotEmpty) return false;
    if (_sameOrigin(api, Uri.tryParse(appApiBase))) return true;
    return isLocalHost(api.host);
  }

  /// localhost, loopback, `*.localhost` / `*.local`, and private-LAN
  /// addresses (10/8, 172.16/12, 192.168/16, IPv6 unique-local fc00::/7).
  static bool isLocalHost(String rawHost) {
    final host = rawHost.toLowerCase().replaceAll(RegExp(r'^\[|\]$'), '');
    if (host == 'localhost' ||
        host.endsWith('.localhost') ||
        host.endsWith('.local')) {
      return true;
    }
    final address = InternetAddress.tryParse(host);
    if (address == null) return false;
    if (address.isLoopback) return true;
    final bytes = address.rawAddress;
    if (address.type == InternetAddressType.IPv4) {
      return bytes[0] == 10 ||
          (bytes[0] == 172 && bytes[1] >= 16 && bytes[1] <= 31) ||
          (bytes[0] == 192 && bytes[1] == 168);
    }
    return (bytes[0] & 0xFE) == 0xFC;
  }

  static bool _sameOrigin(Uri a, Uri? b) =>
      b != null &&
      a.scheme == b.scheme &&
      a.host.toLowerCase() == b.host.toLowerCase() &&
      a.port == b.port;

  static String _trimBase(String base) => base.replaceAll(RegExp(r'/+$'), '');
}

/// Listens for `rapidmart://` and verified https links — the one that
/// cold-started the app and any opened while it runs — and opens the known
/// ones: Screen Builder previews, and content links (product, store,
/// promotion, referral, order… — see AppLinkParser, docs/ENGAGEMENT.md
/// §Links) handed to [openContent].
///
/// Links that arrive before the splash has finished routing are held and
/// opened once [markReady] is called (the splash's own navigation would
/// otherwise replace them).
class DeepLinkService extends GetxService {
  DeepLinkService({
    required Stream<Uri> links,
    required String Function() appApiBase,
    required void Function(ScreenPreviewLink link) openPreview,
    Object? Function(Uri uri)? parseContent,
    void Function(Object target)? openContent,
  })  : _links = links,
        _appApiBase = appApiBase,
        _openPreview = openPreview,
        _parseContent = parseContent,
        _openContent = openContent;

  final Stream<Uri> _links;
  final String Function() _appApiBase;
  final void Function(ScreenPreviewLink link) _openPreview;
  final Object? Function(Uri uri)? _parseContent;
  final void Function(Object target)? _openContent;
  StreamSubscription<Uri>? _subscription;
  Object? _pending;
  bool _ready = false;

  @override
  void onInit() {
    super.onInit();
    _subscription = _links.listen(handle, onError: (Object error) {
      debugPrint('deep link error: $error');
    });
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }

  /// Routes [uri]; returns false when it was ignored.
  bool handle(Uri uri) {
    final Object? target =
        ScreenDeepLinks.parsePreview(uri, appApiBase: _appApiBase()) ??
            (_openContent != null ? _parseContent?.call(uri) : null);
    if (target == null) {
      debugPrint('ignored deep link ${uri.scheme}://${uri.host}${uri.path}');
      return false;
    }
    if (!_ready) {
      _pending = target;
      return true;
    }
    _open(target);
    return true;
  }

  void _open(Object target) {
    if (target is ScreenPreviewLink) {
      _openPreview(target);
    } else {
      _openContent?.call(target);
    }
  }

  /// The app has finished its launch routing: open a held link on top.
  void markReady() {
    if (_ready) return;
    _ready = true;
    final pending = _pending;
    _pending = null;
    if (pending == null) return;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) => _open(pending))
      ..ensureVisualUpdate();
  }
}
