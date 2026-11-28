import 'package:get/get.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/network/api_client.dart';
import '../../../core/notifications/live_order_notification.dart';
import '../../../core/orders/models/order_models.dart';

/// One page of `GET /api/orders`.
class OrderPage {
  const OrderPage({
    required this.orders,
    required this.currentPage,
    required this.lastPage,
  });

  final List<CustomerOrder> orders;
  final int currentPage;
  final int lastPage;

  bool get hasMore => currentPage < lastPage;
}

/// An order plus the payment method, which the shared order model doesn't
/// carry but the tracking screen needs to tell an unpaid card order (offer
/// "Pay now") from cash on delivery.
class TrackedOrder {
  const TrackedOrder({required this.order, this.paymentMethod});

  final CustomerOrder order;

  /// `cash`, `card`, `wallet`, `apple_pay`, `google_pay`, or null.
  final String? paymentMethod;
}

/// Reads for the order-history screens that need more than the shared
/// OrderRepository gives them: paging (`meta.last_page`) and failures that
/// surface as errors — "couldn't load" and "not found" are different things
/// to tell a customer, and a refused cancel carries the server's reason.
class OrderHistoryRepository {
  OrderHistoryRepository({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  ApiClient get _client => _api..setToken(Get.find<SessionStore>().accessToken);

  /// Hands an iOS Live Activity's push token to the server, which then
  /// updates it on every status change (LiveOrderUpdates).
  /// Hands the server the Live Activity's push token; answers the server's
  /// current state for the card (in the customer's language), if any.
  Future<LiveOrderState?> registerLiveActivity(
      String orderId, String token) async {
    final response = await _client.put('/api/orders/$orderId/live-activity',
        body: {'token': token}, auth: true);
    final data = response['data'];
    return data is Map
        ? LiveOrderState.fromState(Map<String, dynamic>.from(data))
        : null;
  }

  /// The Live Activity's state for an activity without a push token.
  Future<LiveOrderState?> fetchLiveActivity(String orderId) async {
    final response =
        await _client.get('/api/orders/$orderId/live-activity', auth: true);
    final data = response['data'];
    return data is Map
        ? LiveOrderState.fromState(Map<String, dynamic>.from(data))
        : null;
  }

  Future<OrderPage> fetchPage({int page = 1, int perPage = 20}) async {
    final response = await _client.get(
      '/api/orders',
      query: {'page': '$page', 'per_page': '$perPage'},
      auth: true,
    );
    final meta = response['meta'] is Map
        ? Map<String, dynamic>.from(response['meta'] as Map)
        : const <String, dynamic>{};
    return OrderPage(
      orders: (response['data'] as List? ?? const [])
          .whereType<Map>()
          .map((o) => CustomerOrder.fromJson(Map<String, dynamic>.from(o)))
          .toList(growable: false),
      currentPage: meta['current_page'] as int? ?? page,
      lastPage: meta['last_page'] as int? ?? page,
    );
  }

  /// Throws [ApiException] (404 when the order isn't the customer's).
  Future<TrackedOrder> fetchOrder(int id) async {
    final response = await _client.get('/api/orders/$id', auth: true);
    return _tracked(response);
  }

  /// Throws [ApiException] with the server's reason when the order can no
  /// longer be cancelled.
  ///
  /// [reasonCode] is one of [CancelReason]'s codes; [note] the customer's own
  /// words (stored next to the code).
  Future<TrackedOrder> cancel(int id,
      {String? reasonCode, String? note}) async {
    final trimmed = note?.trim();
    final response = await _client.post(
      '/api/orders/$id/cancel',
      body: {
        if (reasonCode != null) 'reason_code': reasonCode,
        if (trimmed != null && trimmed.isNotEmpty) 'reason': trimmed,
      },
      auth: true,
    );
    return _tracked(response);
  }

  /// The printable receipt page (HTML, in the app language and the order's
  /// currency) — the app renders it to a PDF. Throws [ApiException].
  Future<String> fetchReceiptHtml(int id) =>
      _client.getText('/api/orders/$id/receipt', auth: true);

  TrackedOrder _tracked(Map<String, dynamic> response) {
    final data = Map<String, dynamic>.from(response['data'] as Map);
    final payment = data['payment'];
    return TrackedOrder(
      order: CustomerOrder.fromJson(data),
      paymentMethod: payment is Map ? payment['method'] as String? : null,
    );
  }
}
