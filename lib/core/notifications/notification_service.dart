import 'dart:async';
import 'dart:convert';
import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

import '../auth/session_store.dart';
import '../../features/notifications/data/inbox_controller.dart';
import '../../features/screens/data/screen_services.dart';
import '../i18n/locale_controller.dart';
import '../network/api_client.dart';
import '../routes/app_routes.dart';
import 'live_order_notification.dart';
import 'notification_target.dart';

export 'notification_target.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // The system tray shows background notifications. The one exception is
  // the silent `order_live` push: it draws the ongoing live-order card.
  if (message.data['type'] == 'order_live') {
    DartPluginRegistrant.ensureInitialized();
    await LiveOrderNotification.handle(message.data);
  }
}

/// Pushes for customers (docs/NOTIFICATIONS.md): order progress, chat,
/// wallet/refunds, prescriptions, consultations, parcels, admin messages.
/// Tapping one opens what it is about through [NotificationTarget].
class NotificationService extends GetxService {
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final ApiClient _rawApi = ApiClient();

  SessionStore get _session => Get.find<SessionStore>();

  /// Re-attaches the current bearer token before every call.
  ApiClient get _api => _rawApi..setToken(_session.accessToken);

  static const _channelId = 'order_updates';
  static const _channelName = 'Order updates';

  /// The notification that cold-started the app. Held until the splash has
  /// finished routing — opening it any earlier gets replaced by the splash's
  /// own navigation.
  NotificationTarget? _pendingLaunch;

  /// A campaign push that cold-started the app (with or without a
  /// destination): reported as opened once the splash hands over.
  NotificationTarget? _pendingOpened;

  /// Whether the customer wants pushes on this device (Settings toggle).
  bool get pushEnabled => _session.pushEnabled;

  final Completer<void> _ready = Completer<void>();

  /// Completes once [init] has finished (or failed): the splash waits on it,
  /// briefly, before asking for the notification that cold-started the app.
  Future<void> get ready => _ready.future;

  /// Runs un-awaited after runApp (see AppBinding.startPush): nothing here
  /// may hold the first frame. The OS permission prompt is NOT shown here —
  /// it comes after sign-in, behind an explainer (PushPermissionPrompt).
  Future<NotificationService> init() async {
    try {
      await _init();
    } finally {
      if (!_ready.isCompleted) _ready.complete();
    }
    return this;
  }

  /// Whether the OS hasn't been asked yet (iOS, Android 13+).
  Future<bool> get permissionUndecided async {
    try {
      final settings = await _messaging.getNotificationSettings();
      return settings.authorizationStatus == AuthorizationStatus.notDetermined;
    } catch (_) {
      return false;
    }
  }

  /// The customer turned notifications off for this app in the system
  /// settings: the in-app switch alone can't bring them back.
  Future<bool> get permissionDenied async {
    try {
      final settings = await _messaging.getNotificationSettings();
      return settings.authorizationStatus == AuthorizationStatus.denied;
    } catch (_) {
      return false;
    }
  }

  /// Shows the OS prompt; true when notifications are allowed.
  Future<bool> requestPermission() async {
    try {
      final settings = await _messaging.requestPermission(
          alert: true, badge: true, sound: true);
      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } catch (_) {
      return false;
    }
  }

  Future<void> _init() async {
    await _local.initialize(
      settings: const InitializationSettings(
        // Monochrome status-bar icon (res/drawable/ic_notification.xml).
        android: AndroidInitializationSettings('@drawable/ic_notification'),
        // Asked later, with context (PushPermissionPrompt), not at launch.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) =>
          _openPayload(response.payload),
    );

    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: 'Progress of your orders',
          importance: Importance.high,
        ));

    FirebaseMessaging.onMessage.listen((message) {
      if (message.data['type'] == 'order_live') {
        // Silent: just the live card (and screens showing the order).
        LiveOrderNotification.handle(message.data);
        _refreshActiveOrder(message);
        return;
      }
      _refreshInbox();
      _refreshActiveOrder(message);
      _onForeground(message);
    });
    FirebaseMessaging.onMessageOpenedApp
        .listen((message) => _open(NotificationTarget.fromData(message.data)));

    try {
      final initial = await _messaging.getInitialMessage();
      if (initial != null) {
        // Held even without a destination: like a warm tap, it then opens
        // the inbox, where the full text is.
        final target = NotificationTarget.fromData(initial.data);
        _pendingLaunch = target;
        if (target.openedReport != null) _pendingOpened = target;
      }
    } catch (_) {}
    // A foreground banner (local notification) tapped after the app was
    // killed cold-starts it too.
    try {
      final launch = await _local.getNotificationAppLaunchDetails();
      final payload = launch?.notificationResponse?.payload;
      if ((launch?.didNotificationLaunchApp ?? false) && payload != null) {
        final target = _decodePayload(payload);
        if (_pendingLaunch == null && target != null) {
          _pendingLaunch = target;
        }
        if (_pendingOpened == null && target?.openedReport != null) {
          _pendingOpened = target;
        }
      }
    } catch (_) {}

    _messaging.onTokenRefresh.listen((token) {
      if (_session.accessToken != null && pushEnabled) _register(token);
    });
  }

  /// Whether a cold-start notification is still waiting to be opened.
  bool get hasPendingLaunch => _pendingLaunch != null;

  /// Opens a cold-start notification exactly like a warm tap: marks its
  /// inbox copy read and falls back to the inbox for an unknown target.
  void openLaunch(NotificationTarget target) {
    if (_session.accessToken == null) return;
    _markInboxRead(target.notificationId);
    target.open(fallbackToInbox: true);
  }

  /// Opens a cold-start notification the splash couldn't (it routed to
  /// location setup first): called once the app shell is on screen.
  void openPendingLaunch() {
    final target = takePendingLaunch();
    if (target != null) openLaunch(target);
  }

  /// Hands the cold-start notification to the splash, once. Null when the
  /// app was opened normally or the customer is signed out.
  NotificationTarget? takePendingLaunch() {
    final target = _pendingLaunch;
    final opened = _pendingOpened;
    _pendingLaunch = null;
    _pendingOpened = null;
    if (_session.accessToken == null) return null;
    if (opened != null) _reportOpened(opened);
    return target;
  }

  /// An order push (placed, status changed): screens with an active_order
  /// card refetch so it shows the new status.
  void _refreshActiveOrder(RemoteMessage message) {
    final target = NotificationTarget.fromData(message.data);
    if (!target.isOrder) return;
    ScreenServices.maybe?.ordersChanged();
  }

  void _refreshInbox() {
    if (Get.isRegistered<InboxController>()) {
      Get.find<InboxController>().refreshCounts();
    }
  }

  /// Settings toggle: turning push off unregisters this device's token so the
  /// server stops sending; turning it back on registers it again.
  Future<void> setPushEnabled(bool enabled) async {
    await _session.setPushEnabled(enabled);
    if (_session.accessToken == null) return;
    if (enabled) {
      await registerCurrentToken();
    } else {
      await clearToken();
    }
  }

  Future<void> registerCurrentToken() async {
    if (!pushEnabled) return;
    try {
      final token = await _messaging.getToken();
      if (token != null) await _register(token);
    } catch (_) {}
  }

  /// Unregisters this device only (the customer's other devices keep
  /// getting pushes).
  Future<void> clearToken() async {
    try {
      final token = await _currentToken();
      await _api.delete('/api/devices/fcm-token',
          body: {if (token != null) 'fcm_token': token}, auth: true);
    } catch (_) {}
  }

  /// Deletes this install's FCM token locally, so a session that died
  /// server-side (ban, revoked token) can't keep receiving the previous
  /// account's pushes even though it couldn't unregister.
  Future<void> deleteLocalToken() async {
    try {
      await _messaging.deleteToken().timeout(const Duration(seconds: 6));
    } catch (_) {}
  }

  Future<String?> _currentToken() async {
    try {
      return await _messaging.getToken().timeout(const Duration(seconds: 6));
    } catch (_) {
      return null;
    }
  }

  Future<void> _register(String token) async {
    try {
      await _api.post('/api/devices/fcm-token',
          body: deviceRegistrationBody(token, locale: _localeCode()),
          auth: true);
    } catch (_) {}
  }

  /// What this device tells the server: the token, which app it is, the
  /// platform and the app language (pushes are written in it).
  @visibleForTesting
  static Map<String, dynamic> deviceRegistrationBody(String token,
          {String? locale, TargetPlatform? platform}) =>
      {
        'fcm_token': token,
        'app': 'customer',
        'platform': switch (platform ?? defaultTargetPlatform) {
          TargetPlatform.iOS || TargetPlatform.macOS => 'ios',
          _ => 'android',
        },
        if (locale != null && locale.isNotEmpty) 'locale': locale,
      };

  String? _localeCode() => Get.isRegistered<LocaleController>()
      ? Get.find<LocaleController>().locale.languageCode
      : Get.locale?.languageCode;

  Future<void> _onForeground(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    final target = NotificationTarget.fromData(message.data);
    // Already reading that conversation (by id, or the order's rider chat):
    // the chat screen shows it.
    if (isOpenChat(target, Get.currentRoute)) return;
    await _local.show(
      id: (message.messageId ?? '${target.kind}:${target.ref}').hashCode &
          0x7fffffff,
      title: notification.title,
      body: notification.body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(_channelId, _channelName,
            importance: Importance.high, priority: Priority.high),
        iOS: DarwinNotificationDetails(),
      ),
      payload: jsonEncode(target.toJson()),
    );
  }

  /// Whether [currentRoute] is the conversation a chat push is about.
  @visibleForTesting
  static bool isOpenChat(NotificationTarget target, String currentRoute) {
    if (!target.isChat) return false;
    final id = target.action == 'chat' ? int.tryParse(target.ref) : null;
    if (id != null && currentRoute == AppRoutes.chatWithId(id)) return true;
    final orderId = int.tryParse(target.orderId ?? '');
    return orderId != null &&
        currentRoute == AppRoutes.chatWithOrderId(orderId);
  }

  void _openPayload(String? payload) {
    final target = _decodePayload(payload);
    if (target != null) _open(target);
  }

  static NotificationTarget? _decodePayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map) {
        return NotificationTarget.fromData(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // Older payloads were a bare order id.
    }
    return NotificationTarget(
        kind: 'order_status', action: 'order', ref: payload, orderId: payload);
  }

  /// A tapped push: mark its inbox copy read, then open what it is about
  /// (the inbox when this build doesn't know the target).
  void _open(NotificationTarget target) {
    if (_session.accessToken == null) return;
    _markInboxRead(target.notificationId);
    _reportOpened(target);
    NotificationRouter.app().route(target, fallbackToInbox: true);
  }

  /// Campaign pushes: tell the server it was opened (fire-and-forget,
  /// idempotent server-side).
  void _reportOpened(NotificationTarget target) {
    final body = target.openedReport;
    if (body == null) return;
    _api
        .post('/api/notifications/opened', body: body, auth: true)
        .then((_) {}, onError: (Object _) {});
  }

  void _markInboxRead(String? id) {
    if (id == null) return;
    _api.post('/api/notifications/$id/read', auth: true).then((_) {
      _refreshInbox();
    }).catchError((Object _) {});
  }
}
