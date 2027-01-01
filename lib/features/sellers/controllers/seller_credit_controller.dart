import 'package:get/get.dart';

import '../data/seller_credit_repository.dart';

class SellerCreditController extends GetxController {
  SellerCreditController({
    SellerCreditRepository? repository,
  }) : _repository = repository ?? Get.find<SellerCreditRepository>();
  final SellerCreditRepository _repository;

  // -------------------------------------------------
  // GLOBAL KYC STATUS
  // -------------------------------------------------

  final globalLoading = false.obs;

  final globalStatus = Rxn<Map<String, dynamic>>();

  final globalDocuments = <Map<String, dynamic>>[].obs;

  // Records returned by the global endpoint, if the API
  // includes a vendor/request collection.
  final allVendorRequests = <Map<String, dynamic>>[].obs;

  final globalError = RxnString();

  // -------------------------------------------------
  // SINGLE VENDOR KYC STATUS
  // -------------------------------------------------

  final vendorLoading = false.obs;

  final vendorStatus = Rxn<Map<String, dynamic>>();

  final vendorDocuments = <Map<String, dynamic>>[].obs;

  final vendorError = RxnString();

  String? selectedVendorId;

  // -------------------------------------------------
  // STATUS HELPERS
  // -------------------------------------------------

  String get globalStatusValue => _readStatus(globalStatus.value);

  String get vendorStatusValue => _readStatus(vendorStatus.value);

  bool get isGlobal => globalStatus.value?['is_global'] == true;

  bool get isVendorVerified => vendorStatusValue.toLowerCase() == 'verified';

  bool get isVendorRejected => vendorStatusValue.toLowerCase() == 'rejected';

  bool get isVendorSubmitted => vendorStatusValue.toLowerCase() == 'submitted';

  String _readStatus(Map<String, dynamic>? data) {
    if (data == null) return 'pending';

    return (data['status'] ?? data['overall_status'] ?? 'pending')
        .toString()
        .toLowerCase();
  }

  // -------------------------------------------------
  // RESPONSE HELPERS
  // -------------------------------------------------

  dynamic _extractPayload(Map<String, dynamic> response) {
    return response['data'] ?? response;
  }

  Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return null;
  }

  List<Map<String, dynamic>> _asMapList(dynamic value) {
    if (value is! List) return [];

    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  List<Map<String, dynamic>> _extractVendorRequests(
    Map<String, dynamic> data,
  ) {
    // The global endpoint may expose its records under one of
    // these collection keys. Keep the raw global response too.
    const keys = [
      'vendors',
      'requests',
      'vendor_requests',
      'credit_requests',
      'items',
    ];

    for (final key in keys) {
      final records = data[key];

      if (records is List) {
        return _asMapList(records);
      }
    }

    return [];
  }

  // -------------------------------------------------
  // FETCH GLOBAL KYC STATUS
  // -------------------------------------------------

  Future<void> fetchGlobalStatus({
    bool forceRefresh = false,
  }) async {
    if (globalLoading.value) return;

    globalLoading.value = true;
    globalError.value = null;

    try {
      final response = await _repository.fetchAllVendorKycStatus();

      final payload = _extractPayload(response);

      final data = _asMap(payload);

      if (data != null) {
        globalStatus.value = data;

        globalDocuments.assignAll(
          _asMapList(data['documents']),
        );

        allVendorRequests.assignAll(
          _extractVendorRequests(data),
        );
      } else if (payload is List) {
        globalStatus.value = null;
        allVendorRequests.assignAll(
          _asMapList(payload),
        );
        globalDocuments.clear();
      } else {
        throw const FormatException(
          'Invalid global KYC response.',
        );
      }
    } catch (error) {
      globalError.value = error.toString();
    } finally {
      globalLoading.value = false;
    }
  }

  // -------------------------------------------------
  // FETCH SINGLE VENDOR KYC STATUS
  // -------------------------------------------------

  Future<void> fetchVendorStatus({
    required String vendorId,
  }) async {
    if (vendorId.trim().isEmpty) {
      vendorError.value = 'Vendor ID is required.';
      return;
    }

    if (vendorLoading.value) return;

    selectedVendorId = vendorId;

    vendorLoading.value = true;
    vendorError.value = null;

    try {
      final response = await _repository.fetchVendorKycStatus(
        vendorId: vendorId,
      );

      final payload = _extractPayload(response);
      final data = _asMap(payload);

      if (data == null) {
        throw const FormatException(
          'Invalid vendor KYC response.',
        );
      }

      vendorStatus.value = data;

      vendorDocuments.assignAll(
        _asMapList(data['documents']),
      );
    } catch (error) {
      vendorError.value = error.toString();
    } finally {
      vendorLoading.value = false;
    }
  }

  // =====================================================
// CREDIT REQUEST LIST
// =====================================================

  final creditRequests = <Map<String, dynamic>>[].obs;

  final creditVendorSummaries = <Map<String, dynamic>>[].obs;

  final creditRequestSummary = Rxn<Map<String, dynamic>>();

  final creditRequestsLoading = false.obs;
  final creditRequestsLoadingMore = false.obs;
  final creditRequestsError = RxnString();

  final creditRequestStatusFilter = 'all'.obs;
  final creditTypeFilter = 'all'.obs;

  final hasMoreCreditRequests = false.obs;

  int _creditCurrentPage = 1;
  int _creditLastPage = 1;
  int _creditPerPage = 20;

// =====================================================
// CREDIT REQUEST DETAIL
// =====================================================

  final creditRequestDetail = Rxn<Map<String, dynamic>>();

  final creditRequestDetailLoading = false.obs;
  final creditRequestDetailError = RxnString();

// =====================================================
// FETCH CREDIT REQUESTS
// =====================================================

  Future<void> loadCreditRequests({
    bool reset = true,
  }) async {
    if (creditRequestsLoading.value || creditRequestsLoadingMore.value) {
      return;
    }

    if (!reset && !hasMoreCreditRequests.value) return;

    final nextPage = reset ? 1 : _creditCurrentPage + 1;

    if (reset) {
      creditRequestsLoading.value = true;
      creditRequestsError.value = null;
    } else {
      creditRequestsLoadingMore.value = true;
    }

    try {
      final status = creditRequestStatusFilter.value;
      final creditType = creditTypeFilter.value;

      final response = await _repository.fetchCreditRequests(
        status: status == 'all' ? null : status,
        creditType: creditType == 'all' ? null : creditType,
        page: nextPage,
        perPage: _creditPerPage,
      );

      final rawData = response['data'];

      final List<Map<String, dynamic>> newRequests = _creditMapList(rawData);

      if (reset) {
        creditRequests.assignAll(newRequests);
      } else {
        final existingIds =
            creditRequests.map((item) => item['id']?.toString()).toSet();

        for (final item in newRequests) {
          if (!existingIds.contains(item['id']?.toString())) {
            creditRequests.add(item);
          }
        }
      }

      final rawSummary = response['summary'];

      if (rawSummary is Map) {
        final summary = Map<String, dynamic>.from(rawSummary);

        creditRequestSummary.value = summary;

        final vendors = _creditMapList(summary['vendors']);

        if (vendors.isNotEmpty) {
          creditVendorSummaries.assignAll(vendors);
        } else {
          creditVendorSummaries.assignAll(
            _groupCreditRequests(creditRequests.toList()),
          );
        }
      } else {
        creditRequestSummary.value = null;

        creditVendorSummaries.assignAll(
          _groupCreditRequests(creditRequests.toList()),
        );
      }

      final meta = response['meta'];

      if (meta is Map) {
        _creditCurrentPage = _creditInt(meta['current_page']) ?? nextPage;

        _creditLastPage = _creditInt(meta['last_page']) ?? nextPage;
      } else {
        _creditCurrentPage = nextPage;
        _creditLastPage = nextPage;
      }

      hasMoreCreditRequests.value = _creditCurrentPage < _creditLastPage;
    } catch (error) {
      creditRequestsError.value = error.toString();
    } finally {
      creditRequestsLoading.value = false;
      creditRequestsLoadingMore.value = false;
    }
  }

// =====================================================
// FILTERS
// =====================================================

  Future<void> setCreditRequestStatusFilter(String value) async {
    creditRequestStatusFilter.value = value;

    await loadCreditRequests(reset: true);
  }

  Future<void> setCreditTypeFilter(String value) async {
    creditTypeFilter.value = value;

    await loadCreditRequests(reset: true);
  }

// =====================================================
// PAGINATION + REFRESH
// =====================================================

  Future<void> loadMoreCreditRequests() async {
    if (!hasMoreCreditRequests.value) return;

    await loadCreditRequests(reset: false);
  }

  Future<void> refreshCreditRequests() async {
    await loadCreditRequests(reset: true);
  }

// =====================================================
// REQUEST DETAIL
// =====================================================

  Future<void> fetchCreditRequestDetail({
    required int requestId,
  }) async {
    creditRequestDetailLoading.value = true;
    creditRequestDetailError.value = null;
    creditRequestDetail.value = null;

    try {
      final response = await _repository.fetchCreditRequestDetail(
        requestId: requestId,
      );

      final data = response['data'];

      if (data is! Map) {
        throw const FormatException(
          'Invalid credit request detail response.',
        );
      }

      creditRequestDetail.value = Map<String, dynamic>.from(data);
    } catch (error) {
      creditRequestDetailError.value = error.toString();
    } finally {
      creditRequestDetailLoading.value = false;
    }
  }

// =====================================================
// HELPERS
// =====================================================

  List<Map<String, dynamic>> _creditMapList(dynamic value) {
    if (value is! List) return [];

    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  int? _creditInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  /// Fallback when the backend does not include summary.vendors.
  /// Groups individual requests by vendor ID.
  List<Map<String, dynamic>> _groupCreditRequests(
    List<Map<String, dynamic>> requests,
  ) {
    final grouped = <String, Map<String, dynamic>>{};

    for (final request in requests) {
      final vendor = request['vendor'] is Map
          ? Map<String, dynamic>.from(request['vendor'])
          : <String, dynamic>{};

      final vendorId = (request['vendor_id'] ?? vendor['id'] ?? '').toString();

      if (vendorId.isEmpty) continue;

      final group = grouped.putIfAbsent(
        vendorId,
        () => {
          'vendor_id': vendorId,
          'vendor_name': request['vendor_name'] ?? vendor['name'] ?? vendorId,
          'vendor_logo': request['vendor_logo'] ?? vendor['logo'],
          'vendor_city': request['vendor_city'] ?? vendor['city'],
          'requests_count': 0,
          'requests': <Map<String, dynamic>>[],
        },
      );

      final items = group['requests'] as List;

      items.add(request);
      group['requests_count'] = items.length;
    }

    return grouped.values.toList();
  }

  // -------------------------------------------------
  // REFRESH
  // -------------------------------------------------

  Future<void> refreshGlobalStatus() async {
    await fetchGlobalStatus(forceRefresh: true);
  }

  Future<void> refreshVendorStatus() async {
    final vendorId = selectedVendorId;

    if (vendorId == null) return;

    await fetchVendorStatus(vendorId: vendorId);
  }

  Future<void> refreshAll({
    required String vendorId,
  }) async {
    await Future.wait([
      fetchGlobalStatus(forceRefresh: true),
      fetchVendorStatus(vendorId: vendorId),
    ]);
  }

  // -------------------------------------------------
  // RESET
  // -------------------------------------------------

  void clearVendorData() {
    selectedVendorId = null;
    vendorStatus.value = null;
    vendorDocuments.clear();
    vendorError.value = null;
  }

  void clearGlobalData() {
    globalStatus.value = null;
    globalDocuments.clear();
    allVendorRequests.clear();
    globalError.value = null;
  }
}
