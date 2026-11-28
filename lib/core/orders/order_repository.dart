import 'package:get/get.dart';

import '../auth/session_store.dart';
import '../network/api_client.dart';
import 'delivery_slots.dart';
import 'models/order_models.dart';
import 'models/review_prompt.dart';
import 'prescription_cover.dart';

class OrderRepository extends GetxService {
  OrderRepository({
    SessionStore? sessionStore,
    ApiClient? apiClient,
  })  : _sessionStore = sessionStore ?? Get.find<SessionStore>(),
        _api = apiClient ?? ApiClient();

  final SessionStore _sessionStore;
  final ApiClient _api;

  /// Re-attaches the current bearer token before every call — the session can
  /// change (login, refresh, logout) after this repository was constructed.
  ApiClient get _client {
    _api.setToken(_sessionStore.accessToken);
    return _api;
  }

  /// Authoritative price breakdown before committing.
  ///
  /// The server reprices from its own data, so this is what the customer will
  /// actually be charged — not a client-side estimate.
  Future<OrderQuote> quote({
    required List<OrderLineInput> items,
    int? addressId,
    double tip = 0,
    String? promoCode,
    String? paymentMethod,
    String? scheduledFor,
    bool pickup = false,
  }) async {
    final response = await _client.post(
      '/api/orders/quote',
      body: {
        'items': items.map((i) => i.toJson()).toList(),
        // Collected at the store: no address, no delivery fee.
        if (pickup) 'fulfillment_type': 'pickup',
        if (addressId != null && !pickup) 'address_id': addressId,
        'tip': tip,
        if (promoCode != null && promoCode.isNotEmpty) 'promo_code': promoCode,
        // Lets promotions limited to a payment method price correctly.
        if (paymentMethod != null) 'payment_method': paymentMethod,
        if (scheduledFor != null) 'scheduled_for': scheduledFor,
      },
      auth: true,
    );

    return OrderQuote.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }

  Future<CustomerOrder> place({
    required List<OrderLineInput> items,
    required int? addressId,
    required String paymentMethod,
    bool pickup = false,
    double tip = 0,
    String? promoCode,
    String? deliveryNotes,
    List<String> deliveryInstructions = const [],
    String? receiverName,
    String? receiverPhone,
    int? prescriptionId,
    PrescriptionCover? prescription,
    double? expectedDiscount,
    String? scheduledFor,
  }) async {
    final response = await _client.post(
      '/api/orders',
      body: {
        'items': items.map((i) => i.toJson()).toList(),
        if (pickup) 'fulfillment_type': 'pickup',
        if (!pickup) 'address_id': addressId,
        'payment_method': paymentMethod,
        'tip': tip,
        if (promoCode != null && promoCode.isNotEmpty) 'promo_code': promoCode,
        if (deliveryNotes != null && deliveryNotes.isNotEmpty)
          'delivery_notes': deliveryNotes,
        // Doorstep tiles (DeliveryInstruction codes on the server).
        if (deliveryInstructions.isNotEmpty)
          'delivery_instructions': deliveryInstructions,
        // Ordering for someone else (both or neither).
        if (receiverName != null && receiverPhone != null) ...{
          'receiver_name': receiverName,
          'receiver_phone': receiverPhone,
        },
        if (prescriptionId != null) 'prescription_id': prescriptionId,
        ...?prescription?.toJson(),
        // The discount the customer was quoted: the server refuses (422)
        // rather than quietly charge more if an offer ran out meanwhile.
        if (expectedDiscount != null) 'expected_discount': expectedDiscount,
        // A delivery slot start (null = as soon as possible).
        if (scheduledFor != null) 'scheduled_for': scheduledFor,
      },
      auth: true,
    );

    return CustomerOrder.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }

  /// The slots a store offers for scheduled orders (empty when it doesn't).
  Future<List<DeliveryDay>> deliverySlots(String storeSlug) async {
    final response = await _client
        .get('/api/sellers/${Uri.encodeComponent(storeSlug)}/delivery-slots');
    return DeliveryDay.listFromJson(response['data']);
  }

  Future<List<CustomerOrder>> fetchOrders({bool activeOnly = false}) async {
    final response = await _client.get(
      '/api/orders',
      query: {if (activeOnly) 'active': '1'},
      auth: true,
    );

    return (response['data'] as List? ?? const [])
        .whereType<Map>()
        .map((o) => CustomerOrder.fromJson(Map<String, dynamic>.from(o)))
        .toList(growable: false);
  }

  /// Null when the order can't be loaded for any reason. Prefer
  /// [loadOrder] where "not found" and "offline" need different screens.
  Future<CustomerOrder?> fetchOrder(int id) async {
    try {
      return await loadOrder(id);
    } catch (_) {
      return null;
    }
  }

  /// Like [fetchOrder] but throws [ApiException] / network errors, so the
  /// caller can tell a failed request from a missing order and offer Retry.
  Future<CustomerOrder> loadOrder(int id) async {
    final response = await _client.get('/api/orders/$id', auth: true);
    return CustomerOrder.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  /// Throws [ApiException] with the server's message (not delivered yet,
  /// review window closed…) so the screen can show it. A 409 means the order
  /// was already rated (e.g. a double tap) — callers treat that as done.
  Future<void> rate(int id,
      {required int sellerRating,
      int? riderRating,
      String? comment,
      List<ItemRatingInput> items = const []}) async {
    await _client.post(
      '/api/orders/$id/rating',
      body: {
        'seller_rating': sellerRating,
        if (riderRating != null && riderRating > 0) 'rider_rating': riderRating,
        if (comment != null && comment.trim().isNotEmpty)
          'comment': comment.trim(),
        if (items.isNotEmpty) 'items': items.map((i) => i.toJson()).toList(),
      },
      auth: true,
    );
  }

  /// The last delivered order to ask "How was your order?" about, or null
  /// when there is nothing to ask.
  Future<ReviewPrompt?> fetchReviewPrompt() async {
    final response = await _client.get('/api/orders/review-prompt', auth: true);
    return ReviewPrompt.tryParse(response['data']);
  }

  /// "Not now" on the review sheet: the server stops asking about [orderId].
  Future<void> dismissReviewPrompt(int orderId) async {
    await _client.post('/api/orders/$orderId/review-prompt/dismiss',
        body: const {}, auth: true);
  }

  /// Null when cancelling failed. Prefer [cancelOrder], which keeps the
  /// server's reason (e.g. "the store already accepted it").
  Future<CustomerOrder?> cancel(int id, {String? reason}) async {
    try {
      return await cancelOrder(id, reason: reason);
    } catch (_) {
      return null;
    }
  }

  /// Throws [ApiException] carrying the server's message on refusal.
  Future<CustomerOrder> cancelOrder(int id, {String? reason}) async {
    final response = await _client.post(
      '/api/orders/$id/cancel',
      body: {if (reason != null) 'reason': reason},
      auth: true,
    );
    return CustomerOrder.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }
}
