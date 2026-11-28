import 'package:flutter/foundation.dart';
import 'package:rapidmart_screens/rapidmart_screens.dart';

/// Where a share / deep link leads (docs/ENGAGEMENT.md §Links).
sealed class AppLinkTarget {
  const AppLinkTarget();
}

/// Anything the Screen Builder router already knows (store, product,
/// category, promotion, collection, app destination, order by id…).
@immutable
class ActionLinkTarget extends AppLinkTarget {
  const ActionLinkTarget(this.action);

  final ScreenAction action;

  @override
  bool operator ==(Object other) =>
      other is ActionLinkTarget &&
      other.action.type == action.type &&
      other.action.ref == action.ref &&
      mapEquals(other.action.params, action.params);

  @override
  int get hashCode => Object.hash(action.type, action.ref);

  @override
  String toString() =>
      'ActionLinkTarget(${action.type.name}:${action.ref} ${action.params})';
}

/// An invite link: pre-fill the referral code.
@immutable
class ReferralLinkTarget extends AppLinkTarget {
  const ReferralLinkTarget(this.code);

  final String code;

  @override
  bool operator ==(Object other) =>
      other is ReferralLinkTarget && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'ReferralLinkTarget($code)';
}

/// An order share link carries the order NUMBER; the app resolves it to the
/// customer's own order id (`GET /api/orders/lookup/{number}`).
@immutable
class OrderNumberLinkTarget extends AppLinkTarget {
  const OrderNumberLinkTarget(this.number);

  final String number;

  @override
  bool operator ==(Object other) =>
      other is OrderNumberLinkTarget && other.number == number;

  @override
  int get hashCode => number.hashCode;

  @override
  String toString() => 'OrderNumberLinkTarget($number)';
}

/// Parses the app's content links:
///
///   rapidmart://<action-type>/<ref>?module=…   any ScreenAction type
///   rapidmart://referral/<code> (or r/<code>)  invite
///   rapidmart://order/<id or number>
///   rapidmart://order/<id>?rate=<1–5>          rate it (Live Activity stars)
///   https://<site>/p/<id>?m=<module>[&o=1]     product (o=1: official store)
///   https://<site>/s/<slug>                    store / restaurant
///   https://<site>/promo/<id>                  promotion
///   https://<site>/r/<code>                    invite
///   https://<site>/o/<number>                  order
///
/// https links are only honoured on [allowedHosts] (the bootstrap's share
/// origin), so a link to some other site is never routed. Anything unknown
/// or malformed returns null. `screen-preview` links are not handled here.
abstract final class AppLinkParser {
  static final _slug = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_-]{0,119}$');
  static final _code = RegExp(r'^[A-Za-z0-9]{3,32}$');
  static final _orderNumber = RegExp(r'^[A-Za-z0-9-]{3,40}$');
  static final _id = RegExp(r'^[0-9]{1,12}$');

  static const _actionTypes = {
    'store': ScreenActionType.store,
    'product': ScreenActionType.product,
    'category': ScreenActionType.category,
    'screen': ScreenActionType.screen,
    'search': ScreenActionType.search,
    'module': ScreenActionType.module,
    'promotion': ScreenActionType.promotion,
    'app': ScreenActionType.app,
    'collection': ScreenActionType.collection,
    'order': ScreenActionType.order,
  };

  static AppLinkTarget? parse(
    Uri uri, {
    String scheme = 'rapidmart',
    Set<String> allowedHosts = const {},
  }) {
    final uriScheme = uri.scheme.toLowerCase();
    if (uriScheme == scheme.toLowerCase()) return _custom(uri);
    if (uriScheme == 'https' || uriScheme == 'http') {
      final host = uri.host.toLowerCase();
      if (host.isEmpty ||
          !allowedHosts.map((h) => h.toLowerCase()).contains(host)) {
        return null;
      }
      return _web(uri.pathSegments.where((s) => s.isNotEmpty).toList(),
          uri.queryParameters);
    }
    return null;
  }

  static AppLinkTarget? _custom(Uri uri) {
    final segments = <String>[
      if (uri.host.isNotEmpty) uri.host,
      ...uri.pathSegments.where((s) => s.isNotEmpty),
    ];
    if (segments.isEmpty) return null;
    final type = segments.first.toLowerCase();
    final ref = segments.length > 1
        ? Uri.decodeComponent(segments.sublist(1).join('/'))
        : '';
    final query = uri.queryParameters;

    if (type == 'referral' || type == 'r') return _referral(ref);
    if (type == 'order' && ref.isNotEmpty && !_id.hasMatch(ref)) {
      return _order(ref);
    }

    final actionType = _actionTypes[type];
    if (actionType == null) return null;
    if (ref.isEmpty && actionType != ScreenActionType.search) return null;

    final params = <String, dynamic>{
      if (query['module'] case final m? when _slug.hasMatch(m)) 'module': m,
      if (query['category'] case final c? when _slug.hasMatch(c)) 'category': c,
      if (query['official'] == '1' || query['official'] == 'true')
        'official': true,
      // A star tapped on the Live Activity (`order/<id>?rate=4`).
      if (actionType == ScreenActionType.order)
        if (int.tryParse(query['rate'] ?? '') case final stars?
            when stars >= 1 && stars <= 5)
          'rate': stars,
    };
    return ActionLinkTarget(ScreenAction(
        type: actionType, rawType: type, ref: ref, params: params));
  }

  static AppLinkTarget? _web(List<String> segments, Map<String, String> query) {
    if (segments.length != 2) return null;
    final ref = Uri.decodeComponent(segments[1]);
    switch (segments[0].toLowerCase()) {
      case 'p':
        if (!_id.hasMatch(ref)) return null;
        final module = query['m'];
        return ActionLinkTarget(ScreenAction(
          type: ScreenActionType.product,
          rawType: 'product',
          ref: ref,
          params: {
            if (module != null && _slug.hasMatch(module)) 'module': module,
            // The official store's products have their own page.
            if (query['o'] == '1') 'official': true,
          },
        ));
      case 's':
        if (!_slug.hasMatch(ref)) return null;
        return ActionLinkTarget(ScreenAction(
            type: ScreenActionType.store, rawType: 'store', ref: ref));
      case 'promo':
        if (!_id.hasMatch(ref)) return null;
        return ActionLinkTarget(ScreenAction(
            type: ScreenActionType.promotion, rawType: 'promotion', ref: ref));
      case 'r':
        return _referral(ref);
      case 'o':
        return _order(ref);
    }
    return null;
  }

  static AppLinkTarget? _referral(String code) =>
      _code.hasMatch(code) ? ReferralLinkTarget(code.toUpperCase()) : null;

  static AppLinkTarget? _order(String number) => _orderNumber.hasMatch(number)
      ? OrderNumberLinkTarget(number.toUpperCase())
      : null;
}

/// Builds the https share links (falls back to the custom scheme when the
/// bootstrap sent no share origin).
abstract final class ShareLinks {
  static String product(String? baseUrl, int id,
      {String? module, bool official = false, String scheme = 'rapidmart'}) {
    final m = module != null && module.isNotEmpty ? module : null;
    if (baseUrl != null) {
      final query = [
        if (m != null) 'm=${Uri.encodeQueryComponent(m)}',
        if (official) 'o=1'
      ];
      return '$baseUrl/p/$id${query.isEmpty ? '' : '?${query.join('&')}'}';
    }
    final query = [
      if (m != null) 'module=${Uri.encodeQueryComponent(m)}',
      if (official) 'official=1'
    ];
    return '$scheme://product/$id${query.isEmpty ? '' : '?${query.join('&')}'}';
  }

  static String store(String? baseUrl, String slug,
          {String scheme = 'rapidmart'}) =>
      baseUrl != null
          ? '$baseUrl/s/${Uri.encodeComponent(slug)}'
          : '$scheme://store/${Uri.encodeComponent(slug)}';

  static String promotion(String? baseUrl, int id,
          {String scheme = 'rapidmart'}) =>
      baseUrl != null ? '$baseUrl/promo/$id' : '$scheme://promotion/$id';

  static String referral(String? baseUrl, String code,
          {String scheme = 'rapidmart'}) =>
      baseUrl != null
          ? '$baseUrl/r/${Uri.encodeComponent(code)}'
          : '$scheme://referral/${Uri.encodeComponent(code)}';
}
