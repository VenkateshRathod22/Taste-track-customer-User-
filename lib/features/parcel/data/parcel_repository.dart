import '../../../core/payments/models/wallet_charge.dart';
import 'dart:typed_data';

import 'package:get/get.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/network/api_client.dart';
import '../models/parcel_quote.dart';

class ParcelRepository extends GetxService {
  ParcelRepository({
    SessionStore? sessionStore,
    ApiClient? apiClient,
  })  : _sessionStore = sessionStore ?? Get.find<SessionStore>(),
        _api = apiClient ?? ApiClient();

  final SessionStore _sessionStore;
  final ApiClient _api;

  ApiClient get _client {
    _api.setToken(_sessionStore.accessToken);
    return _api;
  }

  /// Fare/distance preview shown before the courier request is submitted —
  /// same [ParcelPricingService] math as the real request, just not persisted.
  Future<
      ({
        double distanceKm,
        double fare,
        String? currency,
        String? fareLabel,
        List<String> paymentMethods,
        WalletCharge? wallet,
      })> quote({
    required double pickupLat,
    required double pickupLng,
    required double dropoffLat,
    required double dropoffLng,
    required String vehicle,
  }) async {
    final response = await _client.post(
      '/api/parcel-requests/quote',
      auth: true,
      body: {
        'pickup_lat': pickupLat,
        'pickup_lng': pickupLng,
        'dropoff_lat': dropoffLat,
        'dropoff_lng': dropoffLng,
        'vehicle': vehicle,
      },
    );

    final data = Map<String, dynamic>.from(response['data'] as Map);
    return (
      distanceKm: (data['distance_km'] as num?)?.toDouble() ?? 0,
      fare: (data['fare'] as num?)?.toDouble() ?? 0,
      currency: data['currency'] as String?,
      fareLabel: data['fare_label'] as String?,
      paymentMethods: (data['payment_methods'] as List? ?? const [])
          .whereType<String>()
          .toList(growable: false),
      // Paying the fare from the wallet, in the wallet's currency.
      wallet: WalletCharge.fromJson(data['wallet']),
    );
  }

  Future<ParcelQuote> requestCourier({
    required String pickupLine1,
    String? pickupCity,
    required double pickupLat,
    required double pickupLng,
    required String dropoffLine1,
    String? dropoffCity,
    required double dropoffLat,
    required double dropoffLng,
    required String vehicle,
    String? contents,
    double? declaredValue,
    double? weightKg,
    String? photoUrl,
    String? paymentMethod,
    String? receiverName,
    String? receiverPhone,
  }) async {
    final response = await _client.post(
      '/api/parcel-requests',
      auth: true,
      body: {
        'pickup_line1': pickupLine1,
        'pickup_city': pickupCity,
        'pickup_lat': pickupLat,
        'pickup_lng': pickupLng,
        'dropoff_line1': dropoffLine1,
        'dropoff_city': dropoffCity,
        'dropoff_lat': dropoffLat,
        'dropoff_lng': dropoffLng,
        'vehicle': vehicle,
        'contents': contents,
        if (declaredValue != null) 'declared_value': declaredValue,
        if (weightKg != null) 'weight_kg': weightKg,
        if (photoUrl != null) 'photo_url': photoUrl,
        if (paymentMethod != null) 'payment_method': paymentMethod,
        if (receiverName != null && receiverName.trim().isNotEmpty)
          'receiver_name': receiverName.trim(),
        if (receiverPhone != null && receiverPhone.trim().isNotEmpty)
          'receiver_phone': receiverPhone.trim(),
      },
    );

    return ParcelQuote.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }

  /// Current state of a request the customer made (`GET
  /// /api/parcel-requests/{id}`) — status and, once assigned, the courier.
  Future<ParcelQuote> fetchRequest(int id) async {
    final response = await _client.get('/api/parcel-requests/$id', auth: true);
    return ParcelQuote.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }

  /// The customer's parcels, newest first (`GET /api/parcel-requests`).
  Future<({List<ParcelQuote> parcels, bool hasMore})> history(
      {int page = 1}) async {
    final response = await _client.get('/api/parcel-requests',
        query: {'page': '$page'}, auth: true);
    final meta = response['meta'] is Map
        ? Map<String, dynamic>.from(response['meta'] as Map)
        : const <String, dynamic>{};
    final parcels = (response['data'] as List? ?? const [])
        .whereType<Map>()
        .map((p) => ParcelQuote.fromJson(Map<String, dynamic>.from(p)))
        .toList(growable: false);
    final last = (meta['last_page'] as num?)?.toInt() ?? page;
    return (parcels: parcels, hasMore: page < last);
  }

  /// Calls the request off before pickup; a paid fare is refunded.
  Future<ParcelQuote> cancel(int id, {String? reason}) async {
    final response = await _client.post('/api/parcel-requests/$id/cancel',
        auth: true, body: {if (reason != null) 'reason': reason});
    return ParcelQuote.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }

  /// Uploads the package photo and returns its public URL for `photo_url`.
  Future<String> uploadPhoto(Uint8List bytes) =>
      _client.uploadFile(bytes, 'parcel.jpg', 'parcel-photos');
}
