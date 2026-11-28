import 'package:get/get.dart';

import '../auth/session_store.dart';
import '../network/api_client.dart';
import 'models/payment_models.dart';

class PaymentRepository extends GetxService {
  PaymentRepository({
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

  /// Gateways the operator has enabled, plus the wallet balance. With
  /// [currency] only the gateways that can charge it come back, and with
  /// [amount] too `wallet.charge` previews paying it from the wallet.
  Future<PaymentMethodsResponse> fetchMethods({
    String? currency,
    double? amount,
  }) async {
    final response = await _client.get(
      '/api/payments/methods',
      query: {
        if (currency != null && currency.isNotEmpty) 'currency': currency,
        if (currency != null && currency.isNotEmpty && amount != null)
          'amount': amount.toStringAsFixed(3),
      },
      auth: true,
    );
    return PaymentMethodsResponse.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  /// "Pay in store": a short-lived pass to show at a store's till
  /// (docs/POS_PLAN.md §6.4). [maxAmount] caps what the till may take.
  Future<PosPass> issuePosPass({double? maxAmount}) async {
    final response = await _client.post(
      '/api/pos-pass',
      body: {if (maxAmount != null) 'max_amount': maxAmount},
      auth: true,
    );
    final data = Map<String, dynamic>.from(response['data'] as Map);
    return PosPass(
      code: '${data['code']}',
      expiresAt: DateTime.tryParse('${data['expires_at']}')?.toLocal() ??
          DateTime.now().add(const Duration(minutes: 5)),
    );
  }

  /// Start a gateway payment for an existing order.
  Future<PaymentInitiation> initiateOrderPayment({
    required int orderId,
    required PaymentGateway gateway,
  }) async {
    final response = await _client.post(
      '/api/payments/orders',
      body: {'order_id': orderId, 'gateway': gateway.key},
      auth: true,
    );
    return PaymentInitiation.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  /// Start a gateway payment for a card-paid parcel booking.
  Future<PaymentInitiation> initiateParcelPayment({
    required int parcelId,
    required PaymentGateway gateway,
  }) async {
    final response = await _client.post(
      '/api/payments/parcels',
      body: {'parcel_request_id': parcelId, 'gateway': gateway.key},
      auth: true,
    );
    return PaymentInitiation.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  /// Start a gateway payment for a doctor consultation fee.
  Future<PaymentInitiation> initiateConsultationPayment({
    required int consultationId,
    required PaymentGateway gateway,
  }) async {
    final response = await _client.post(
      '/api/payments/consultations',
      body: {'consultation_id': consultationId, 'gateway': gateway.key},
      auth: true,
    );
    return PaymentInitiation.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  /// Start a gateway payment to top up the wallet.
  Future<PaymentInitiation> initiateTopUp({
    required double amount,
    required PaymentGateway gateway,
  }) async {
    final response = await _client.post(
      '/api/payments/top-up',
      body: {'amount': amount, 'gateway': gateway.key},
      auth: true,
    );
    return PaymentInitiation.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  /// Ask the server to confirm a payment with the provider.
  ///
  /// This is the only thing that decides whether a payment succeeded — the
  /// gateway SDK returning "ok" on device is not proof of settlement.
  Future<PaymentResult> verify(String reference) async {
    final response = await _client.post(
      '/api/payments/$reference/verify',
      auth: true,
    );
    return PaymentResult.fromVerifyJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  Future<WalletSnapshot> fetchWallet() async {
    final response = await _client.get('/api/wallet', auth: true);
    return WalletSnapshot.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }
}
