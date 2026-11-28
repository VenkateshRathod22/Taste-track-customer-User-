import 'dart:async';

import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/notifications/live_order_notification.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/orders/models/order_models.dart';
import '../../../core/payments/models/payment_models.dart';
import '../../../core/payments/payment_service.dart';
import '../../../core/payments/widgets/payment_processing_sheet.dart';
import '../../../core/realtime/models/realtime_models.dart';
import '../../../core/realtime/realtime_service.dart';
import '../../../core/routes/app_routes.dart';
import '../data/order_history_repository.dart';
import '../data/order_receipt_pdf.dart';

class OrderTrackingController extends GetxController {
  /// [orderIdParam] comes from the route when the binding runs, so this
  /// controller never re-reads `Get.parameters` — which follows whichever
  /// route is on top (chat, rating) and would point it at the wrong order.
  OrderTrackingController({String? orderIdParam})
      : orderId = int.tryParse(orderIdParam ?? '');

  final int? orderId;

  final order = Rxn<CustomerOrder>();
  final isLoading = true.obs;
  final error = ''.obs;

  /// The order isn't there (404 or no id), as opposed to a failed load.
  final notFound = false.obs;
  final isCancelling = false.obs;

  /// `cash`, `card`, `wallet`, … — see [awaitingPayment].
  final paymentMethod = RxnString();
  final isPaying = false.obs;

  /// Ticks every 30s while the order is on its way so the ETA counts down
  /// (read [now] inside Obx).
  final clock = 0.obs;
  Timer? _clockTimer;
  DateTime get now {
    clock.value;
    return DateTime.now();
  }

  /// True while the receipt PDF is being built.
  final isBuildingReceipt = false.obs;

  /// Last known rider position, pushed live while a delivery is under way.
  final riderLat = RxnDouble();
  final riderLng = RxnDouble();

  GoogleMapController? _mapController;

  /// Set once the user drags the map, after which we stop yanking the camera
  /// back on every rider ping — they're looking at something deliberately.
  bool _cameraIsUserControlled = false;

  final _orders = OrderHistoryRepository();
  RealtimeService get _realtime => Get.find<RealtimeService>();

  /// True when updates are arriving over the socket rather than the timer.
  ///
  /// Reads the observable before the enabled check on purpose: `&&`
  /// short-circuits, so testing `isEnabled` first would skip `isConnected`
  /// entirely whenever realtime is off — and an Obx wrapping this would
  /// then register no observable at all and throw.
  bool get isLive {
    final connected = _realtime.isConnected.value;

    return connected && _realtime.isEnabled;
  }

  Timer? _poll;
  StreamSubscription<RealtimeEvent>? _events;
  String? _channel;

  /// This screen's own route name, to tell when something is open on top.
  /// Built from the id (as AppNav pushes it) rather than read from
  /// `Get.currentRoute`, which may not be updated yet while binding runs.
  String? get _route =>
      orderId == null ? null : AppRoutes.orderTrackingWithId('$orderId');

  /// Re-tunes the backstop poll whenever the socket drops or comes back —
  /// not only at load — so a connection lost after a "live" load falls back
  /// to the fast poll instead of going up to 2 minutes stale.
  Worker? _connectionWorker;

  /// Catch-up after the socket comes back: events may have been missed.
  StreamSubscription<void>? _reconnects;

  @override
  void onInit() {
    super.onInit();
    _reconnects = _realtime.reconnected.listen((_) {
      final current = order.value;
      if (current != null && !current.isTerminal) unawaited(_refreshQuietly());
    });
    _connectionWorker = ever<bool>(_realtime.isConnected, (_) {
      final current = order.value;
      if (current != null) _syncPolling(current);
    });
    load();
  }

  /// Polling pauses while chat, rating or help sits on top of tracking; the
  /// next tick after returning picks up again.
  bool get _isOnTop => _route == null || Get.currentRoute == _route;

  @override
  void onClose() {
    _connectionWorker?.dispose();
    unawaited(_reconnects?.cancel());
    _clockTimer?.cancel();
    _poll?.cancel();
    _detachRealtime();
    _mapController?.dispose();
    super.onClose();
  }

  /// Every pin the map should frame: rider first so it wins when the camera
  /// can only fit so much.
  List<LatLng> get mapPoints {
    final points = <LatLng>[];

    final lat = riderLat.value;
    final lng = riderLng.value;
    if (lat != null && lng != null) points.add(LatLng(lat, lng));

    final pickup = order.value?.pickup;
    if (pickup != null) points.add(LatLng(pickup.lat, pickup.lng));

    final destination = order.value?.destination;
    if (destination != null) {
      points.add(LatLng(destination.lat, destination.lng));
    }

    return points;
  }

  void onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _fitCamera();
  }

  /// Only user drags count — programmatic moves report themselves too, and
  /// treating those as intent would freeze the camera after the first fit.
  void onCameraMoveStarted() => _cameraIsUserControlled = true;

  /// Re-frames on demand, and re-enables auto-follow.
  Future<void> recenter() async {
    _cameraIsUserControlled = false;
    await _fitCamera();
  }

  Future<void> _fitCamera() async {
    final controller = _mapController;
    final points = mapPoints;

    if (controller == null || points.isEmpty) return;

    if (points.length == 1) {
      await controller
          .animateCamera(CameraUpdate.newLatLngZoom(points.first, 15));
      return;
    }

    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(_boundsOf(points), 56),
    );
  }

  LatLngBounds _boundsOf(List<LatLng> points) {
    var minLat = points.first.latitude;
    var maxLat = points.first.latitude;
    var minLng = points.first.longitude;
    var maxLng = points.first.longitude;

    for (final point in points.skip(1)) {
      minLat = point.latitude < minLat ? point.latitude : minLat;
      maxLat = point.latitude > maxLat ? point.latitude : maxLat;
      minLng = point.longitude < minLng ? point.longitude : minLng;
      maxLng = point.longitude > maxLng ? point.longitude : maxLng;
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  Future<void> load() async {
    final id = orderId;

    if (id == null) {
      error.value = l10n.trackingNotFound;
      notFound.value = true;
      isLoading.value = false;
      return;
    }

    try {
      final fetched = _apply(await _orders.fetchOrder(id));
      error.value = '';
      notFound.value = false;
      // A lab booking's order (an older push, a home card) has its own
      // screen — visit slot and the lab's cancel window — not delivery
      // tracking with a generic cancel.
      if (fetched.isLabBooking && _isOnTop) {
        Get.offNamed(AppRoutes.labBookingWithId('$id'));
        return;
      }
      _attachRealtime(id, fetched);
      _syncPolling(fetched);
    } on ApiException catch (e) {
      // Only a 404 means the order isn't there; anything else is a failure
      // to load, which Retry can fix.
      notFound.value = e.statusCode == 404;
      error.value = e.statusCode == 404
          ? l10n.trackingNotFound
          : '${l10n.trackingLoadFailed} ${e.message}';
    } catch (_) {
      notFound.value = false;
      error.value = l10n.common2NetworkError;
    } finally {
      isLoading.value = false;
    }
  }

  /// Subscribes to the order's private channel.
  ///
  /// The same channel carries the vendor's status transitions, the rider
  /// assignment and the rider's live position, so one subscription covers the
  /// whole screen.
  void _attachRealtime(int id, CustomerOrder current) {
    if (current.isTerminal) {
      _detachRealtime();
      return;
    }

    final channel = RealtimeChannels.order(id);
    if (_channel == channel) return;

    _detachRealtime();
    _channel = channel;
    _events = _realtime.subscribe(channel).listen(_onRealtimeEvent);
  }

  void _detachRealtime() {
    _events?.cancel();
    _events = null;

    final channel = _channel;
    _channel = null;

    if (channel != null) {
      unawaited(_realtime.unsubscribe(channel));
    }
  }

  void _onRealtimeEvent(RealtimeEvent event) {
    switch (event.name) {
      case RealtimeEvents.riderLocation:
        // Position pings are self-contained, so they update the map directly
        // rather than costing a round trip.
        riderLat.value = event.doubleField('lat');
        riderLng.value = event.doubleField('lng');
        _lastPingAt = DateTime.now();

        if (!_cameraIsUserControlled) unawaited(_fitCamera());

      case RealtimeEvents.orderStatusChanged:
      case RealtimeEvents.orderRiderAssigned:
      // The rider handed the job back, arrived, couldn't deliver, the retry,
      // the prescription review.
      case RealtimeEvents.orderRiderUnassigned:
      case RealtimeEvents.orderUpdated:
      // A late webhook payment: the unpaid banner should clear right away.
      case RealtimeEvents.orderPlaced:
        // The broadcast payload is a summary; the screen renders the full
        // order (tracker steps, totals, rider card), so re-fetch rather than
        // patching fields piecemeal and risking a half-updated view.
        unawaited(_refreshQuietly());
    }
  }

  /// Timer refresh, as a backstop.
  ///
  /// Realtime is the primary path, but a socket can be down, unconfigured, or
  /// the app may have missed events while backgrounded — so a slow poll runs
  /// underneath. It backs right off when the socket is healthy.
  void _syncPolling(CustomerOrder current) {
    _poll?.cancel();

    if (current.isTerminal) return;

    final interval =
        isLive ? const Duration(minutes: 2) : const Duration(seconds: 20);

    _poll = Timer.periodic(interval, (_) {
      if (_isOnTop) _refreshQuietly();
    });
  }

  /// Background refresh — never flips the screen back to a spinner.
  Future<void> _refreshQuietly() async {
    final id = orderId;
    if (id == null) return;

    try {
      final fetched = _apply(await _orders.fetchOrder(id));
      _attachRealtime(id, fetched);
      // Stops the timer once the order is delivered/cancelled/rejected.
      _syncPolling(fetched);
    } catch (_) {
      // A failed poll isn't worth surfacing; the next tick will retry.
    }
  }

  @override
  Future<void> refresh() async {
    isLoading.value = true;
    await load();
  }

  CustomerOrder _apply(TrackedOrder tracked) {
    order.value = tracked.order;
    paymentMethod.value = tracked.paymentMethod;
    _syncClock(tracked.order);
    _applyRiderSnapshot(tracked.order.rider);
    _startLiveActivity(tracked.order);
    _refreshTokenlessActivity(tracked.order);
    return tracked.order;
  }

  bool _liveActivityAsked = false;

  /// Set when the activity runs without a push token: the app then redraws
  /// it itself whenever the order's status changes.
  bool _tokenlessActivity = false;
  String? _liveActivityStatus;

  void _refreshTokenlessActivity(CustomerOrder current) {
    if (!_tokenlessActivity || current.status == _liveActivityStatus) return;
    _liveActivityStatus = current.status;
    unawaited(() async {
      try {
        final state = await _orders.fetchLiveActivity('${current.id}');
        if (state != null) await LiveActivityBridge.update(state);
      } catch (_) {
        // Next status change tries again.
      }
    }());
  }

  /// iOS: the lock-screen Live Activity, once per visit to an active order
  /// (no-op on Android, where the `order_live` push draws the card, and on
  /// builds without the widget extension).
  void _startLiveActivity(CustomerOrder current) {
    if (_liveActivityAsked || current.isTerminal) return;
    _liveActivityAsked = true;
    final id = current.id;
    unawaited(() async {
      final token = await LiveActivityBridge.start(
        orderId: id,
        number: current.number,
        store: current.storeName ?? '',
        logoUrl: current.storeLogoUrl,
        state: LiveOrderState(
          orderId: id,
          step: LiveOrderState.stepFor(current.status),
          steps: 4,
          title: current.number,
          body: current.statusLabel,
          etaAt: current.arrivesAt,
          stage: LiveOrderState.stageFor(current.status),
          headline: current.statusLabel,
        ),
      );
      if (token == null || isClosed) return;
      if (token.isEmpty) {
        _tokenlessActivity = true;
        _liveActivityStatus = current.status;
      }
      try {
        // The server's wording replaces the app's first guess right away.
        // No token (push off, a simulator): read it without registering.
        final state = token.isEmpty
            ? await _orders.fetchLiveActivity('$id')
            : await _orders.registerLiveActivity('$id', token);
        if (state != null) await LiveActivityBridge.update(state);
      } catch (_) {
        // The card still shows; it just won't update from the server.
      }
    }());
  }

  /// When the last live `rider.location` ping arrived.
  DateTime? _lastPingAt;

  /// The order's own last-known rider position (`rider.lat/lng`): draws the
  /// rider right away, and keeps the marker moving on the backstop poll when
  /// the socket is down. A live ping newer than the snapshot wins.
  void _applyRiderSnapshot(OrderRider? rider) {
    if (rider == null || !rider.hasPosition) return;
    final at = rider.locatedAt;
    final ping = _lastPingAt;
    if (ping != null && (at == null || !at.isAfter(ping))) return;
    final moved = riderLat.value != rider.lat || riderLng.value != rider.lng;
    riderLat.value = rider.lat;
    riderLng.value = rider.lng;
    if (moved && !_cameraIsUserControlled) unawaited(_fitCamera());
  }

  void _syncClock(CustomerOrder current) {
    if (current.isTerminal || current.arrivesAt == null) {
      _clockTimer?.cancel();
      _clockTimer = null;
      return;
    }
    _clockTimer ??=
        Timer.periodic(const Duration(seconds: 30), (_) => clock.value++);
  }

  /// Renders the receipt to PDF and opens the share sheet. Null on success,
  /// else the message to show.
  Future<String?> shareReceipt() async {
    final current = order.value;
    if (current == null || isBuildingReceipt.value) return null;
    isBuildingReceipt.value = true;
    try {
      await OrderReceiptPdf()
          .share(orderId: current.id, orderNumber: current.number);
      return null;
    } catch (_) {
      return l10n.ordersReceiptFailed;
    } finally {
      isBuildingReceipt.value = false;
    }
  }

  /// A card/wallet order whose payment didn't go through (cancelled sheet,
  /// declined card): it exists and is waiting, so offer to pay again rather
  /// than let the customer place a second order. Cash is settled on delivery.
  bool get awaitingPayment => order.value?.awaitingPayment ?? false;

  /// Retries payment on this same order. Null on success, otherwise what to
  /// tell the customer (nothing for a sheet they dismissed themselves).
  Future<String?> payNow(PaymentGatewayOption option) async {
    final id = orderId;
    if (id == null || isPaying.value) return null;
    isPaying.value = true;
    try {
      // Pending/processing (or a 409 for an attempt still settling) opens
      // the "payment processing" sheet rather than a dead-end snackbar.
      final result = await settleOrWaitForPayment(
          await Get.find<PaymentService>()
              .payForOrder(orderId: id, option: option));
      await _refreshQuietly();
      if (result.succeeded) return null;
      if (result.cancelled) return '';
      return result.message ?? l10n.paymentNotCompleted;
    } finally {
      isPaying.value = false;
    }
  }

  /// Null on success, otherwise the reason to show — the server's own
  /// message when it refused (e.g. the store already accepted).
  Future<String?> cancelOrder({String? reasonCode, String? note}) async {
    final id = orderId;
    if (id == null) return l10n.trackingNotFound;
    if (isCancelling.value) return null;

    isCancelling.value = true;

    try {
      final updated =
          _apply(await _orders.cancel(id, reasonCode: reasonCode, note: note));
      _attachRealtime(id, updated);
      _syncPolling(updated);
      return null;
    } on ApiException catch (e) {
      // Whatever happened, the order's state may have moved on — show it.
      unawaited(_refreshQuietly());
      return e.message.isNotEmpty ? e.message : l10n.trackingCancelFailed;
    } catch (_) {
      return l10n.common2NetworkError;
    } finally {
      isCancelling.value = false;
    }
  }
}
