import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// The live order on the lock screen (UI_UX_IMPROVEMENTS §4.11).
///
/// Android: the silent `order_live` push (LiveOrderUpdates on the server)
/// becomes one ongoing notification per order with a progress bar —
/// placed → preparing → packed → on the way → delivered — updated in place
/// without sound, and removed when the order ends. Runs in the FCM
/// background isolate too, so it initialises the plugin itself.
///
/// iOS: [LiveActivityBridge] starts a Live Activity (widget extension in
/// `ios/RapidOrderLiveActivity/`) and hands its push token to the server.
abstract final class LiveOrderNotification {
  static const channelId = 'order_live';
  static const channelName = 'Live order';

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  /// Notification id for an order's live card (stable per order).
  @visibleForTesting
  static int idFor(int orderId) => 0x30000000 + (orderId & 0x0fffffff);

  /// Shows / updates / removes the card from an `order_live` push's data.
  /// Android only; anything else (or malformed data) is ignored.
  static Future<void> handle(Map<String, dynamic> data,
      {TargetPlatform? platform}) async {
    if ((platform ?? defaultTargetPlatform) != TargetPlatform.android) return;
    final state = LiveOrderState.fromData(data);
    if (state == null) return;
    await _init();
    if (state.ended) {
      await _plugin.cancel(id: idFor(state.orderId));
      return;
    }
    await _plugin.show(
      id: idFor(state.orderId),
      title: state.title,
      body: state.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: 'Your order’s progress, kept on the lock screen',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: true,
          autoCancel: false,
          onlyAlertOnce: true,
          showProgress: true,
          maxProgress: state.steps,
          progress: state.step,
          category: AndroidNotificationCategory.progress,
          visibility: NotificationVisibility.public,
          showWhen: false,
        ),
      ),
      // NotificationTarget's shape: a tap opens the order's tracking.
      payload: jsonEncode({
        'kind': 'order_live',
        'target': {'action': 'order', 'ref': '${state.orderId}'},
        'order_id': '${state.orderId}',
      }),
    );
  }

  static Future<void> _init() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_notification'),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel(
          channelId,
          channelName,
          description: 'Your order’s progress, kept on the lock screen',
          importance: Importance.low,
          playSound: false,
          enableVibration: false,
        ));
    _ready = true;
  }
}

/// One `order_live` state (strings arrive translated).
class LiveOrderState {
  const LiveOrderState({
    required this.orderId,
    required this.step,
    required this.steps,
    required this.title,
    required this.body,
    this.ended = false,
    this.etaAt,
    this.stage = '',
    this.pickup = false,
    this.headline = '',
    this.timeLabel = '',
    this.rider = '',
    this.riderLine = '',
    this.items = '',
    this.track = const [],
    this.ratePrompt = '',
    this.arrivesWord = '',
    this.legStartAt,
  });

  final int orderId;
  final int step;
  final int steps;
  final String title;
  final String body;
  final bool ended;
  final DateTime? etaAt;

  // What the iOS card draws (LiveOrderUpdates::card on the server): its
  // layout, and every label already translated.

  /// placed, preparing, ready, on_the_way, delivered or cancelled.
  final String stage;
  final bool pickup;
  final String headline;

  /// "Arrives 7:42 PM", or "Delivered at 7:39 PM" once it has.
  final String timeLabel;

  /// The rider's first name and vehicle, while one has the order.
  final String rider;
  final String riderLine;

  /// "3 items".
  final String items;

  /// The four step names under the progress track.
  final List<String> track;
  final String ratePrompt;

  /// "Arrives", beside the arrival time the phone formats itself.
  final String arrivesWord;

  /// Pickup: the last leg's bar fills from here to [etaAt].
  final DateTime? legStartAt;

  /// The progress step for an order status, as LiveOrderUpdates numbers
  /// them: placed 0 → preparing 1 → packed 2 → on the way 3 → delivered 4.
  static int stepFor(String status) => switch (status) {
        'accepted' || 'preparing' => 1,
        'ready' => 2,
        'picked_up' || 'on_the_way' => 3,
        'delivered' => 4,
        _ => 0,
      };

  /// The card's stage for an order status (the app's first guess, before
  /// the server's state arrives).
  static String stageFor(String status) => switch (status) {
        'accepted' || 'preparing' => 'preparing',
        'ready' => 'ready',
        'picked_up' || 'on_the_way' => 'on_the_way',
        'delivered' => 'delivered',
        'cancelled' || 'rejected' => 'cancelled',
        _ => 'placed',
      };

  static LiveOrderState? fromData(Map<String, dynamic> data) {
    if (data['type'] != 'order_live') return null;
    return fromState(data);
  }

  /// The server's live state (`LiveOrderUpdates::state`) — the push's data,
  /// or the reply to `PUT /api/orders/{id}/live-activity`.
  static LiveOrderState? fromState(Map<String, dynamic> data) {
    final id = int.tryParse('${data['order_id'] ?? ''}');
    if (id == null) return null;
    final steps = int.tryParse('${data['steps'] ?? ''}') ?? 4;
    String text(String key) => '${data[key] ?? ''}';
    return LiveOrderState(
      orderId: id,
      step: (int.tryParse('${data['step'] ?? ''}') ?? 0).clamp(0, steps),
      steps: steps <= 0 ? 4 : steps,
      title: text('title'),
      body: text('body'),
      ended: data['ended'] == '1' || data['ended'] == true,
      etaAt: DateTime.tryParse(text('eta_at')),
      stage: text('stage'),
      pickup: data['pickup'] == '1' || data['pickup'] == true,
      headline: text('headline'),
      timeLabel: text('time_label'),
      rider: text('rider'),
      riderLine: text('rider_line'),
      items: text('items'),
      track: _labels(data['track']),
      ratePrompt: text('rate_prompt'),
      arrivesWord: text('arrives_word'),
      legStartAt: DateTime.tryParse(text('leg_started_at')),
    );
  }

  /// A list in the reply; a JSON string in the push data (FCM data is
  /// strings only).
  static List<String> _labels(Object? raw) {
    Object? value = raw;
    if (raw is String && raw.startsWith('[')) {
      try {
        value = jsonDecode(raw);
      } on FormatException {
        return const [];
      }
    }
    return value is List
        ? value.map((e) => '$e').toList(growable: false)
        : const [];
  }

  /// The keys `RapidOrderAttributes.ContentState` decodes (LiveActivityChannel).
  Map<String, Object?> toNative() => {
        'orderId': orderId,
        'step': step,
        'steps': steps,
        'title': title,
        'body': body,
        'etaEpoch': _epoch(etaAt),
        'ended': ended,
        'stage': stage,
        'pickup': pickup,
        'headline': headline,
        'timeLabel': timeLabel,
        'rider': rider,
        'riderLine': riderLine,
        'items': items,
        'track': track,
        'ratePrompt': ratePrompt,
        'arrivesWord': arrivesWord,
        'legStartEpoch': _epoch(legStartAt),
      };

  static int _epoch(DateTime? at) => (at?.millisecondsSinceEpoch ?? 0) ~/ 1000;
}

/// iOS Live Activity (ActivityKit). The native side is
/// `ios/Runner/LiveActivityChannel.swift` and the RapidOrderLiveActivity
/// widget extension (`ios/RapidOrderLiveActivity/`); on builds without them,
/// or with Live Activities turned off, every call quietly does nothing.
abstract final class LiveActivityBridge {
  static const _channel = MethodChannel('rapidmart/live_activity');

  /// Starts (or finds) the activity for [orderId]; returns its APNs push
  /// token (hex) for `PUT /api/orders/{id}/live-activity`, "" when it runs
  /// without one (read `GET` instead), or null when there is no activity.
  /// [logoUrl]: the store's logo; the native side shrinks it into the
  /// activity (a widget can't load images itself).
  static Future<String?> start({
    required int orderId,
    required String number,
    required String store,
    String? logoUrl,
    required LiveOrderState state,
  }) async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return null;
    try {
      return await _channel.invokeMethod<String>('start', {
        ...state.toNative(),
        'orderId': orderId,
        'number': number,
        'store': store,
        'logoUrl': logoUrl,
      });
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Applies [state] to the order's activity (an ended state finishes it).
  static Future<void> update(LiveOrderState state) async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    try {
      await _channel.invokeMethod<void>('update', state.toNative());
    } on MissingPluginException {
      // Not built with the extension.
    } on PlatformException {
      // No activity for it.
    }
  }

  static Future<void> end(int orderId) async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    try {
      await _channel.invokeMethod<void>('end', {'orderId': orderId});
    } on MissingPluginException {
      // Not built with the extension.
    } on PlatformException {
      // Already gone.
    }
  }
}
