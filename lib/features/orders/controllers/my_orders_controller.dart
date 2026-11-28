import '../../../core/auth/auth_gate.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';
import 'package:rapidmart_realtime/rapidmart_realtime.dart' show AdaptivePoller;

import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/orders/models/order_models.dart';
import '../../../core/realtime/models/realtime_models.dart';
import '../../../core/realtime/realtime_service.dart';
import '../../../core/catalog/models/product_detail.dart';
import '../../../core/catalog/product_repository.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../cart/reorder_lines.dart';
import '../../../core/payments/models/payment_models.dart';
import '../../../core/payments/payment_service.dart';
import '../../../core/payments/widgets/payment_processing_sheet.dart';
import '../data/order_history_repository.dart';
import '../data/order_receipt_pdf.dart';

/// Tabs on the orders screen; labels are localized in the screen.
enum OrderTab { active, past }

class MyOrdersController extends GetxController
    with GetSingleTickerProviderStateMixin, WidgetsBindingObserver {
  /// The app shell's Orders tab keeps its own instance under this tag, so
  /// the "My orders" route opened from Profile never shares (or deletes) it.
  static const tabTag = 'orders-tab';

  late final TabController tabController;

  final orders = <CustomerOrder>[].obs;
  final isLoading = true.obs;
  final error = ''.obs;

  /// Paging through `meta.last_page`; the lists call [loadMore] near the end.
  final isLoadingMore = false.obs;
  final hasMore = false.obs;
  int _page = 1;
  final _history = OrderHistoryRepository();

  /// Mirrors [tabController] so the custom tab bar can rebuild from Obx.
  final tabIndex = 0.obs;

  /// Bumped every 30s while orders are in flight, so "Arriving in N min"
  /// counts down instead of repeating the minutes promised at placement.
  final clock = 0.obs;
  Timer? _clockTimer;

  /// The order whose "Pay now" / receipt is running, for the card spinners.
  final payingOrderId = RxnInt();
  final receiptOrderId = RxnInt();

  RealtimeService get _realtime => Get.find<RealtimeService>();
  CartController get _cart => Get.find<CartController>();

  /// One subscription per in-flight order, keyed by channel so re-syncing
  /// after a refresh only touches what actually changed.
  final _subscriptions = <String, StreamSubscription<RealtimeEvent>>{};

  /// Coalesces a burst of events — a vendor accepting three orders at once
  /// should cost one list refresh, not three.
  Timer? _refreshDebounce;

  /// The backstop while orders are in flight (audit3: this list had none):
  /// every 45 s when the socket is down or realtime is off, not at all while
  /// it is live, and right away after a reconnect. Runs only in front.
  late final AdaptivePoller _poller = AdaptivePoller(
    client: _realtime.client,
    interval: const Duration(seconds: 45),
    onPoll: _refreshQuietly,
  );

  /// Still moving — these are the ones worth tracking.
  List<CustomerOrder> get active =>
      orders.where((o) => !o.isTerminal).toList(growable: false);

  /// Delivered, cancelled or rejected — the "Past" tab.
  List<CustomerOrder> get completed =>
      orders.where((o) => o.isTerminal).toList(growable: false);

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: OrderTab.values.length, vsync: this);
    tabController.addListener(() => tabIndex.value = tabController.index);
    WidgetsBinding.instance.addObserver(this);
    load();
  }

  /// Back from the background: statuses may have moved while away.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _poller.resume(poll: false);
        if (active.isNotEmpty) unawaited(refreshQuietly());
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _poller.pause();
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  void selectTab(int index) {
    tabIndex.value = index;
    tabController.animateTo(index);
  }

  /// Rebuilds this order's basket and drops the customer in the cart. Prices
  /// come back from the catalog at checkout, so stale amounts self-correct.
  /// Order lines being rebuilt — guards double taps.
  final reorderingOrderId = RxnInt();

  /// Rebuilds this order's lines as they are today ([ReorderLines]): same
  /// options and notes, current prices incl. options, the prescription flag
  /// and the right basket. Unavailable lines are skipped and counted.
  Future<void> reorder(CustomerOrder order) async {
    if (reorderingOrderId.value != null) return;
    reorderingOrderId.value = order.id;
    try {
      final ids = order.items
          .map((item) => item.productId)
          .whereType<int>()
          .toSet()
          .toList(growable: false);
      Map<int, ProductDetail>? current;
      if (ids.isNotEmpty && Get.isRegistered<ProductRepository>()) {
        try {
          final found =
              await Get.find<ProductRepository>().fetchDetailsByIds(ids);
          current = {for (final d in found) d.summary.id: d};
        } catch (_) {
          current = null; // Offline: rebuild from the order; cart re-prices.
        }
      }

      final plan = ReorderLines.build(order, current);
      if (plan.lines.isEmpty) {
        RapidToast.error(
          l10n.ordersItemsUnavailable,
          title: l10n.ordersCannotReorder,
        );
        return;
      }

      for (final line in plan.lines) {
        final item = line.item;
        _cart.addItem(
          shopId: line.basket.shopId,
          shopKind: line.basket.kind,
          shopName: line.shopName.isNotEmpty
              ? line.shopName
              : AppConfigController.currentSiteTitle,
          shopImage: order.storeLogoUrl,
          productId: item.productId,
          title: item.title,
          price: item.price,
          qty: item.qty,
          imageUrl: item.imageUrl,
          unit: item.unit,
          variantLabel: item.variantLabel,
          optionIds: item.optionIds,
          notes: item.notes,
          requiresPrescription: item.requiresPrescription,
          stockQty: item.stockQty,
        );
      }

      if (plan.skipped > 0) {
        RapidToast.warning(
          l10n.ordersReorderSomeUnavailable(plan.skipped),
          title: l10n.ordersReorder,
        );
      }
      AppNav.toCart();
    } finally {
      reorderingOrderId.value = null;
    }
  }

  /// Pays an unpaid card/wallet order again from the list. Null on success,
  /// '' when the customer dismissed the sheet, else the message to show.
  Future<String?> payNow(
      CustomerOrder order, PaymentGatewayOption option) async {
    if (payingOrderId.value != null) return '';
    payingOrderId.value = order.id;
    try {
      // Pending/processing (or a 409 for an attempt still settling) opens
      // the "payment processing" sheet rather than a dead-end snackbar.
      final result = await settleOrWaitForPayment(
          await Get.find<PaymentService>()
              .payForOrder(orderId: order.id, option: option));
      await _refreshQuietly();
      if (result.succeeded) return null;
      if (result.cancelled) return '';
      return result.message ?? l10n.paymentNotCompleted;
    } catch (_) {
      return l10n.common2NetworkError;
    } finally {
      payingOrderId.value = null;
    }
  }

  /// Renders the order's receipt to PDF and opens the share sheet. Null on
  /// success, else the message to show.
  Future<String?> shareReceipt(CustomerOrder order) async {
    if (receiptOrderId.value != null) return null;
    receiptOrderId.value = order.id;
    try {
      await OrderReceiptPdf()
          .share(orderId: order.id, orderNumber: order.number);
      return null;
    } catch (_) {
      return l10n.ordersReceiptFailed;
    } finally {
      receiptOrderId.value = null;
    }
  }

  /// Runs the countdown clock only while something is on its way.
  void _syncClock() {
    final needed = orders.any((o) => !o.isTerminal && o.arrivesAt != null);
    if (!needed) {
      _clockTimer?.cancel();
      _clockTimer = null;
      return;
    }
    _clockTimer ??=
        Timer.periodic(const Duration(seconds: 30), (_) => clock.value++);
  }

  @override
  void onClose() {
    _clockTimer?.cancel();
    _refreshDebounce?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _poller.stop();
    _clearSubscriptions();
    tabController.dispose();
    super.onClose();
  }

  Future<void> load() async {
    // Guest mode: no account, no orders (the tab shows a sign-in prompt).
    if (!AuthGate.signedIn) {
      orders.clear();
      hasMore.value = false;
      isLoading.value = false;
      error.value = '';
      return;
    }
    isLoading.value = true;
    error.value = '';

    try {
      final page = await _history.fetchPage();
      orders.assignAll(page.orders);
      _page = page.currentPage;
      hasMore.value = page.hasMore;
      _syncSubscriptions();
    } on ApiException catch (e) {
      error.value = e.statusCode == 401
          ? l10n.common2SessionExpired
          : '${l10n.ordersLoadFailed} ${e.message}';
    } catch (_) {
      error.value = l10n.common2NetworkError;
    } finally {
      isLoading.value = false;
    }
  }

  /// Next page of history. Failures stay quiet; scrolling again retries.
  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;
    isLoadingMore.value = true;
    try {
      final page = await _history.fetchPage(page: _page + 1);
      final seen = orders.map((o) => o.id).toSet();
      orders.addAll(page.orders.where((o) => !seen.contains(o.id)));
      _page = page.currentPage;
      hasMore.value = page.hasMore;
      _syncSubscriptions();
    } catch (_) {
      // Keep what we have.
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Watches every active order so the list reorders itself the moment a store
  /// accepts or a rider delivers, without the user pulling to refresh.
  void _syncSubscriptions() {
    final wanted = {
      for (final order in active) RealtimeChannels.order(order.id),
    };

    for (final channel in _subscriptions.keys.toList()) {
      if (wanted.contains(channel)) continue;

      _subscriptions.remove(channel)?.cancel();
      unawaited(_realtime.unsubscribe(channel));
    }

    for (final channel in wanted) {
      if (_subscriptions.containsKey(channel)) continue;

      _subscriptions[channel] =
          _realtime.subscribe(channel).listen(_onRealtimeEvent);
    }

    // Poll only while something can still change.
    wanted.isEmpty ? _poller.stop() : _poller.start();
    _syncClock();
  }

  void _onRealtimeEvent(RealtimeEvent event) {
    // Rider position pings don't change anything the list renders.
    if (event.name == RealtimeEvents.riderLocation) return;

    _refreshDebounce?.cancel();
    _refreshDebounce = Timer(
      const Duration(milliseconds: 400),
      () => unawaited(_refreshQuietly()),
    );
  }

  /// Quiet refresh for the shell's Orders tab when it is shown again.
  Future<void> refreshQuietly() =>
      isLoading.value ? Future.value() : _refreshQuietly();

  /// Reloads without the spinner, so a live update doesn't blank the list the
  /// user is reading.
  Future<void> _refreshQuietly() async {
    try {
      // Refresh the newest page in place and keep the older pages already
      // scrolled in, so a live update doesn't throw the customer's place away.
      final page = await _history.fetchPage();
      final fresh = {for (final o in page.orders) o.id};
      orders.assignAll([
        ...page.orders,
        ...orders.where((o) => !fresh.contains(o.id)),
      ]);
      _syncSubscriptions();
    } catch (_) {
      // Keep showing what we have; the next event or a manual refresh retries.
    }
  }

  void _clearSubscriptions() {
    for (final entry in _subscriptions.entries) {
      entry.value.cancel();
      unawaited(_realtime.unsubscribe(entry.key));
    }
    _subscriptions.clear();
  }
}
