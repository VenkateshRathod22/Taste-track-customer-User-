import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:rapidmart_screens/rapidmart_screens.dart';

import '../../features/cart/controllers/cart_controller.dart';
import '../../features/parcel/screens/parcel_requested_screen.dart';
import '../../features/screens/host/app_screen_navigator.dart';
import '../../features/support/screens/ticket_detail_screen.dart';
import '../../features/screens/host/screen_action_router.dart';
import '../navigation/app_nav.dart';
import '../routes/app_routes.dart';

/// Where a tapped notification should take the customer
/// (docs/NOTIFICATIONS.md "Payload contract").
///
/// Built from an FCM data payload or an inbox row, so both route the same
/// way. Every notification carries a generic `target` — `{action, ref,
/// params}` using the Screen Builder action vocabulary (order, store,
/// product, promotion, app, url, screen…) plus a few notification-only
/// actions (chat, prescription) — so new kinds route without new app code.
/// Rows and pushes from before targets existed fall back to `order_id` /
/// `prescription_id`.
class NotificationTarget {
  const NotificationTarget({
    required this.kind,
    this.action,
    this.ref = '',
    this.params = const {},
    this.notificationId,
    this.orderId,
    this.prescriptionId,
    this.campaignId,
  });

  /// `order_status`, `chat_message`, `wallet_credited`, `prescription_*`…
  final String kind;

  /// Target action; null when the notification points nowhere.
  final String? action;
  final String ref;
  final Map<String, dynamic> params;

  /// The inbox row this push copies (marked read when the push is tapped).
  final String? notificationId;

  final String? orderId;
  final String? prescriptionId;

  /// Set on notification campaign pushes (docs/NOTIFICATION_CAMPAIGNS.md):
  /// a tap is reported with [openedReport].
  final int? campaignId;

  factory NotificationTarget.fromData(Map<String, dynamic> data) {
    String? text(Object? value) {
      final s = value?.toString().trim() ?? '';
      return s.isEmpty ? null : s;
    }

    final kind = text(data['kind']) ?? text(data['type']) ?? '';
    final orderId = text(data['order_id']);
    final prescriptionId = text(data['prescription_id']);

    var raw = data['target'];
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        raw = jsonDecode(raw);
      } catch (_) {
        raw = null;
      }
    }

    String? action;
    var ref = '';
    var params = const <String, dynamic>{};
    if (raw is Map && text(raw['action']) != null) {
      action = text(raw['action']);
      ref = text(raw['ref']) ?? '';
      final p = raw['params'];
      if (p is Map) params = Map<String, dynamic>.from(p);
    } else if (text(data['target_action']) != null) {
      action = text(data['target_action']);
      ref = text(data['target_ref']) ?? '';
    } else if (kind.startsWith('prescription')) {
      action = 'prescription';
      ref = prescriptionId ?? '';
    } else if (orderId != null) {
      action = 'order';
      ref = orderId;
    }

    // Context some senders put next to the target rather than inside it
    // (`module`, `official` — admin/campaign product and store targets, lab
    // order pushes): fold it into the params the router reads. The target's
    // own params win.
    final module = text(data['module']);
    final official = data['official'];
    if (module != null && !params.containsKey('module')) {
      params = {...params, 'module': module};
    }
    if ((official == true || official == 'true' || official == '1') &&
        !params.containsKey('official')) {
      params = {...params, 'official': true};
    }

    return NotificationTarget(
      kind: kind,
      action: action,
      ref: ref,
      params: params,
      notificationId: text(data['notification_id']),
      orderId: orderId,
      prescriptionId: prescriptionId,
      campaignId: int.tryParse(text(data['campaign_id']) ?? ''),
    );
  }

  /// Body for `POST /api/notifications/opened` when this is a campaign push;
  /// null for every other notification.
  Map<String, dynamic>? get openedReport => campaignId == null
      ? null
      : {
          'campaign_id': campaignId,
          if (notificationId != null) 'notification_id': notificationId,
        };

  bool get hasDestination => action != null && action != 'none';

  bool get isChat => action == 'chat' || kind == 'chat_message';

  /// Order-related: screens showing an active order refetch.
  bool get isOrder => kind.startsWith('order') || action == 'order';

  /// Payload for a local (foreground) notification; [fromData] reads it back.
  Map<String, dynamic> toJson() => {
        'kind': kind,
        if (action != null)
          'target': {
            'action': action,
            'ref': ref,
            if (params.isNotEmpty) 'params': params,
          },
        if (notificationId != null) 'notification_id': notificationId,
        if (orderId != null) 'order_id': orderId,
        if (prescriptionId != null) 'prescription_id': prescriptionId,
        if (campaignId != null) 'campaign_id': '$campaignId',
      };

  /// Opens the screen this notification is about — the notifications inbox
  /// when this build doesn't know the target.
  void open({bool fallbackToInbox = false}) =>
      NotificationRouter.app().route(this, fallbackToInbox: fallbackToInbox);
}

/// The destinations notifications need on top of the Screen Builder ones.
abstract class NotificationNavigator implements ScreenNavigator {
  void toChat(int conversationId);
  void toMessages();
  void toPrescription(String? id);
  void toCoupons();
  void toNotifications();

  /// A support ticket's conversation (target `ticket`, ref = ticket id).
  void toTicket(int id);

  /// One parcel's live tracking (`app:parcel` with `parcel_request_id`).
  void toParcel(int id);

  /// A lab test booking (target `lab_booking`, ref = the booking's order id).
  void toLabBooking(String orderId);
}

/// Maps a [NotificationTarget] to a screen:
///
/// | action        | destination |
/// |---------------|-------------|
/// | chat          | that conversation (ref = conversation id); messages list without one |
/// | prescription  | that prescription; the list without an id |
/// | app: messages / coupons / notifications | those screens |
/// | lab_booking   | that lab booking (also `order` with `params.module = lab_test`) |
/// | anything else | ScreenActionRouter (order, store, product, promotion, app, url, screen…) |
class NotificationRouter {
  NotificationRouter(this.navigator, {this.officialGrocerySlug});

  /// On the app's routes, with the official grocery store from the
  /// bootstrap — the same context links get (EngagementLinkOpener.router).
  factory NotificationRouter.app() => NotificationRouter(
        const AppNotificationNavigator(),
        officialGrocerySlug: CartController.officialGrocerySlug,
      );

  final NotificationNavigator navigator;

  /// The platform's own grocery store (bootstrap
  /// `links.official_grocery_slug`): its store targets open the grocery
  /// module, like everywhere else.
  final String? officialGrocerySlug;

  /// Returns whether it led somewhere. With [fallbackToInbox] (taps on a
  /// push), a target the app doesn't know opens the notifications inbox,
  /// where the full text is.
  bool route(NotificationTarget target, {bool fallbackToInbox = false}) {
    final routed = _route(target);
    if (!routed && fallbackToInbox) navigator.toNotifications();
    return routed;
  }

  bool _route(NotificationTarget target) {
    final action = target.action;
    if (action == null || action == 'none') return false;
    final ref = target.ref.trim();

    switch (action) {
      case 'chat':
        final id = int.tryParse(ref);
        if (id != null) {
          navigator.toChat(id);
        } else {
          navigator.toMessages();
        }
        return true;
      case 'prescription':
        navigator.toPrescription(ref.isEmpty ? null : ref);
        return true;
      case 'ticket':
        final id = int.tryParse(ref);
        if (id == null) return false;
        navigator.toTicket(id);
        return true;
      case 'lab_booking':
        if (int.tryParse(ref) == null) return false;
        navigator.toLabBooking(ref);
        return true;
      case 'order':
        // A lab booking's order has its own screen (slot, lab cancel rule).
        if (target.params['module'] == 'lab_test' &&
            int.tryParse(ref) != null) {
          navigator.toLabBooking(ref);
          return true;
        }
      case 'app':
        final parcelId =
            int.tryParse('${target.params['parcel_request_id'] ?? ''}');
        if (ref == 'parcel' && parcelId != null) {
          navigator.toParcel(parcelId);
          return true;
        }
        switch (ref) {
          case 'messages':
            navigator.toMessages();
            return true;
          case 'coupons':
            navigator.toCoupons();
            return true;
          case 'notifications':
            navigator.toNotifications();
            return true;
        }
    }

    return ScreenActionRouter(
      navigator: navigator,
      screenKey: 'notification',
      officialGrocerySlug: officialGrocerySlug,
    ).route(ScreenAction(
      type: ScreenActionType.parse(action),
      rawType: action,
      ref: ref,
      params: target.params,
    ));
  }
}

/// [NotificationNavigator] on the app's routes.
class AppNotificationNavigator extends AppScreenNavigator
    implements NotificationNavigator {
  const AppNotificationNavigator();

  static const _couponsRoute = '/coupons';

  @override
  void toChat(int conversationId) => AppNav.toChat(conversationId);

  @override
  void toMessages() => AppNav.toMessages();

  @override
  void toPrescription(String? id) =>
      id == null ? AppNav.toPrescriptions() : AppNav.toPrescriptionStatus(id);

  /// "My coupons" where the build has it; the wallet otherwise.
  @override
  void toCoupons() {
    var exists = false;
    try {
      exists =
          Get.routeTree.matchRoute(_couponsRoute).route?.name == _couponsRoute;
    } catch (_) {}
    exists ? AppNav.toNamed(_couponsRoute) : AppNav.toNamed(AppRoutes.wallet);
  }

  @override
  void toNotifications() => AppNav.toNotifications();

  /// GetX names these pages by type and skips duplicates, so ticket B tapped
  /// while ticket A is open would do nothing: replace the open one instead.
  @override
  void toTicket(int id) =>
      _replaceOrPush(ticketRoute, () => TicketDetailScreen(ticketId: id));

  @override
  void toParcel(int id) =>
      _replaceOrPush(parcelRoute, () => ParcelRequestedScreen(requestId: id));

  @override
  void toLabBooking(String orderId) => AppNav.toLabBooking(orderId);

  /// The route names GetX gives these type-built pages.
  static const ticketRoute = '/TicketDetailScreen';
  static const parcelRoute = '/ParcelRequestedScreen';

  static void _replaceOrPush(String routeName, Widget Function() page) {
    if (Get.currentRoute == routeName) {
      Get.off<void>(page, routeName: routeName, preventDuplicates: false);
    } else {
      Get.to<void>(page, routeName: routeName, preventDuplicates: false);
    }
  }
}
