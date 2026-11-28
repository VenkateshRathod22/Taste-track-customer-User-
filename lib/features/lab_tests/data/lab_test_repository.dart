import '../../../core/payments/models/wallet_charge.dart';
import 'package:get/get.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/network/api_client.dart';
import '../models/lab_booking.dart';
import '../models/lab_test.dart';
import '../models/lab_test_package.dart';

class LabTestCatalog {
  const LabTestCatalog({required this.tests, required this.packages});

  final List<LabTest> tests;
  final List<LabTestPackage> packages;
}

/// The server's price for a selection, in the lab's currency.
class LabQuote {
  const LabQuote(
      {required this.total,
      required this.currency,
      this.labId,
      this.wallet,
      this.includedTests = const []});

  /// Every test the selection covers, packages expanded.
  final List<LabIncludedTest> includedTests;

  final double total;
  final String currency;
  final int? labId;

  /// What paying [total] from the wallet would take, in the wallet's own
  /// currency (docs/CURRENCY_EXCHANGE.md); null from an older backend.
  final WalletCharge? wallet;
}

class LabTestRepository extends GetxService {
  LabTestRepository({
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

  Future<LabTestCatalog> catalog({String? search}) async {
    final response = await _client.get(
      '/api/lab-tests',
      auth: true,
      query: {if (search != null && search.isNotEmpty) 'search': search},
    );
    final data = Map<String, dynamic>.from(response['data'] as Map);

    return LabTestCatalog(
      tests: (data['tests'] as List? ?? const [])
          .map((item) =>
              LabTest.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      packages: (data['packages'] as List? ?? const [])
          .map((item) =>
              LabTestPackage.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
    );
  }

  Future<LabQuote> quote(
      {required List<int> testIds, required List<int> packageIds}) async {
    final response = await _client.post(
      '/api/lab-tests/quote',
      auth: true,
      body: {'test_ids': testIds, 'package_ids': packageIds},
    );
    final data = Map<String, dynamic>.from(response['data'] as Map);
    final lab = data['lab'];
    return LabQuote(
      total: (data['total'] as num?)?.toDouble() ?? 0,
      currency: data['currency'] as String? ?? '',
      labId: lab is Map ? lab['id'] as int? : null,
      wallet: WalletCharge.fromJson(data['wallet']),
      includedTests: LabIncludedTest.listFrom(data['included_tests']),
    );
  }

  /// The lab's collection slots with what's left in each. [bookingId] (when
  /// rescheduling) doesn't count that booking against its own slot.
  Future<LabAvailability> slots({
    List<int> testIds = const [],
    List<int> packageIds = const [],
    int? labId,
    int? bookingId,
  }) async {
    final query = <String, dynamic>{
      if (labId != null) 'lab_id': '$labId',
      if (bookingId != null) 'booking_id': '$bookingId',
      for (var i = 0; i < testIds.length; i++) 'test_ids[$i]': '${testIds[i]}',
      for (var i = 0; i < packageIds.length; i++)
        'package_ids[$i]': '${packageIds[i]}',
    };
    final response = await _client.get('/api/lab-tests/slots',
        auth: true, query: Map<String, String>.from(query));
    return LabAvailability.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }

  /// Books the selection. A `wallet` booking is paid straight away; a
  /// `card` one is paid next through the order-payment flow.
  Future<LabBooking> book({
    required List<int> testIds,
    required List<int> packageIds,
    required DateTime slotStart,
    required DateTime slotEnd,
    int? addressId,
    String? instructions,
    String paymentMethod = 'card',
  }) async {
    final response = await _client.post(
      '/api/lab-tests/book',
      auth: true,
      body: {
        'test_ids': testIds,
        'package_ids': packageIds,
        // Exact instants as the server sent them (UTC).
        'slot_start': slotStart.toUtc().toIso8601String(),
        'slot_end': slotEnd.toUtc().toIso8601String(),
        if (addressId != null) 'address_id': addressId,
        if (instructions != null && instructions.trim().isNotEmpty)
          'instructions': instructions.trim(),
        'payment_method': paymentMethod,
      },
    );

    return LabBooking.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }

  Future<({List<LabBooking> items, bool hasMore})> bookings(
      {int page = 1}) async {
    final response = await _client
        .get('/api/lab-tests/bookings', auth: true, query: {'page': '$page'});
    final items = (response['data'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => LabBooking.fromJson(Map<String, dynamic>.from(item)))
        .toList();
    final meta = response['meta'];
    final lastPage = meta is Map ? (meta['last_page'] as int? ?? 1) : 1;
    return (items: items, hasMore: page < lastPage);
  }

  Future<LabBooking> booking(int id) async {
    final response =
        await _client.get('/api/lab-tests/bookings/$id', auth: true);
    return LabBooking.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }

  Future<LabBooking> cancel(int id) async {
    final response =
        await _client.post('/api/lab-tests/bookings/$id/cancel', auth: true);
    return LabBooking.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }

  Future<LabBooking> reschedule(int id, LabSlot slot) async {
    final response = await _client.post(
      '/api/lab-tests/bookings/$id/reschedule',
      auth: true,
      body: {
        'slot_start': slot.start.toUtc().toIso8601String(),
        'slot_end': slot.end.toUtc().toIso8601String(),
      },
    );
    return LabBooking.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }
}
