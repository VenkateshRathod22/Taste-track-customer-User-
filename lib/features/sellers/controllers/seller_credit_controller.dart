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

  int _creditRequestGeneration = 0;
  int _creditCurrentPage = 1;
  int _creditLastPage = 1;

  static const int _creditPerPage = 20;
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
    // Pagination requests should not overlap.
    // Filter requests (reset=true) can replace an ongoing request.
    if (!reset) {
      if (creditRequestsLoading.value ||
          creditRequestsLoadingMore.value ||
          !hasMoreCreditRequests.value) {
        return;
      }
    }

    // Each request gets a generation number.
    // Only the newest request is allowed to update the screen.
    final generation = ++_creditRequestGeneration;

    final nextPage = reset ? 1 : _creditCurrentPage + 1;

    if (reset) {
      creditRequestsLoading.value = true;
      creditRequestsError.value = null;

      // Clear previous filter results immediately.
      creditRequests.clear();
      creditVendorSummaries.clear();
      creditRequestSummary.value = null;

      hasMoreCreditRequests.value = false;
      _creditCurrentPage = 1;
      _creditLastPage = 1;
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

      // Ignore stale responses from previous filter selections.
      if (generation != _creditRequestGeneration) return;

      final rawData = response['data'];

      if (rawData is! List) {
        throw const FormatException(
          'Invalid credit requests response.',
        );
      }

      final newRequests = _creditMapList(rawData);

      if (reset) {
        creditRequests.assignAll(newRequests);
      } else {
        final existingIds =
            creditRequests.map((item) => item['id']?.toString()).toSet();

        for (final item in newRequests) {
          final id = item['id']?.toString();

          if (id != null && !existingIds.contains(id)) {
            creditRequests.add(item);
            existingIds.add(id);
          }
        }
      }

      // Read summary.
      final rawSummary = response['summary'];

      if (rawSummary is Map) {
        final summary = Map<String, dynamic>.from(rawSummary);

        creditRequestSummary.value = summary;

        // Respect the backend's vendor grouping, even when the list is empty.
        final vendorsFromApi = summary['vendors'] is List
            ? _creditMapList(summary['vendors'])
            : <Map<String, dynamic>>[];

        creditVendorSummaries.assignAll(
          _buildFilteredVendorSummaries(
            summaryVendors: vendorsFromApi,
            requests: creditRequests.toList(),
            status: status,
            creditType: creditType,
          ),
        );
      } else {
        creditRequestSummary.value = null;

        creditVendorSummaries.assignAll(
          _buildFilteredVendorSummaries(
            summaryVendors: const [],
            requests: creditRequests.toList(),
            status: status,
            creditType: creditType,
          ),
        );
      }

      // Pagination.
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
      if (generation == _creditRequestGeneration) {
        creditRequestsError.value = error.toString();
      }
    } finally {
      // An older request must not turn off the latest request's loading state.
      if (generation == _creditRequestGeneration) {
        creditRequestsLoading.value = false;
        creditRequestsLoadingMore.value = false;
      }
    }
  }

// =====================================================
// FILTERS
// =====================================================

  Future<void> setCreditRequestStatusFilter(String value) async {
    if (creditRequestStatusFilter.value == value) return;

    creditRequestStatusFilter.value = value;

    await loadCreditRequests(reset: true);
  }

  Future<void> setCreditTypeFilter(String value) async {
    if (creditTypeFilter.value == value) return;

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

  // =====================================================
// FILTER VENDOR SUMMARIES
// =====================================================

  String _requestStatus(Map<String, dynamic> request) {
    return (request['status'] ?? '').toString().toLowerCase().trim();
  }

  String _requestCreditType(Map<String, dynamic> request) {
    return (request['credit_type'] ?? request['credits_type'] ?? '')
        .toString()
        .toLowerCase()
        .trim();
  }

  num _requestAmount(dynamic value) {
    if (value is num) return value;

    return num.tryParse(value?.toString() ?? '') ?? 0;
  }

  DateTime? _requestDate(Map<String, dynamic> request) {
    final value = request['requested_at'] ?? request['created_at'];

    if (value == null) return null;

    return DateTime.tryParse(value.toString());
  }

  bool _matchesCreditFilters(
    Map<String, dynamic> request, {
    required String status,
    required String creditType,
  }) {
    final requestStatus = _requestStatus(request);
    final requestType = _requestCreditType(request);

    final statusMatches = status == 'all' || requestStatus == status;

    final typeMatches = creditType == 'all' || requestType == creditType;

    return statusMatches && typeMatches;
  }

  List<Map<String, dynamic>> _buildFilteredVendorSummaries({
    required List<Map<String, dynamic>> summaryVendors,
    required List<Map<String, dynamic>> requests,
    required String status,
    required String creditType,
  }) {
    // Group top-level request records by vendor ID as a fallback.
    final requestsByVendor = <String, List<Map<String, dynamic>>>{};

    for (final request in requests) {
      final vendor = request['vendor'] is Map
          ? Map<String, dynamic>.from(request['vendor'])
          : <String, dynamic>{};

      final vendorId = (request['vendor_id'] ?? vendor['id'] ?? '').toString();

      if (vendorId.isEmpty) continue;

      requestsByVendor.putIfAbsent(vendorId, () => []).add(request);
    }

    final sourceVendors = summaryVendors.isNotEmpty
        ? summaryVendors
        : _groupCreditRequests(requests);

    final result = <Map<String, dynamic>>[];

    for (final vendor in sourceVendors) {
      final vendorId = (vendor['vendor_id'] ?? '').toString();

      // Prefer the detailed nested requests from summary.vendors.
      // If missing, use the top-level data records.
      final nestedRequests = _creditMapList(vendor['requests']);

      final sourceRequests = nestedRequests.isNotEmpty
          ? nestedRequests
          : requestsByVendor[vendorId] ?? <Map<String, dynamic>>[];

      final filteredRequests = sourceRequests
          .where(
            (request) => _matchesCreditFilters(
              request,
              status: status,
              creditType: creditType,
            ),
          )
          .toList();

      // If this vendor has request records, exclude it when none match.
      if (sourceRequests.isNotEmpty && filteredRequests.isEmpty) {
        continue;
      }

      // When individual records are unavailable, use the latest vendor
      // fields as a fallback. This cannot identify older matching requests.
      if (sourceRequests.isEmpty) {
        final latestStatus =
            (vendor['latest_status'] ?? '').toString().toLowerCase();

        final latestType =
            (vendor['latest_credit_type'] ?? '').toString().toLowerCase();

        if (status != 'all' && status != latestStatus) continue;
        if (creditType != 'all' && creditType != latestType) continue;

        result.add({
          ...vendor,
          'requests': <Map<String, dynamic>>[],
        });

        continue;
      }

      // Latest request first.
      filteredRequests.sort((a, b) {
        final dateA = _requestDate(a);
        final dateB = _requestDate(b);

        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;

        return dateB.compareTo(dateA);
      });

      final latest = filteredRequests.first;

      final totalRequested = filteredRequests.fold<num>(
        0,
        (total, request) =>
            total +
            _requestAmount(
              request['requested_amount'] ?? request['amount'],
            ),
      );

      final totalApproved = filteredRequests.fold<num>(
        0,
        (total, request) =>
            total +
            _requestAmount(
              request['approved_amount'],
            ),
      );

      result.add({
        ...vendor,
        'requests': filteredRequests,
        'requests_count': filteredRequests.length,
        'total_requested_amount': totalRequested,
        'total_approved_amount': totalApproved,
        'latest_status': latest['status'] ?? vendor['latest_status'],
        'latest_status_label':
            latest['status_label'] ?? vendor['latest_status_label'],
        'latest_credit_type': latest['credit_type'] ?? latest['credits_type'],
        'latest_requested_amount':
            latest['requested_amount'] ?? latest['amount'],
        'latest_approved_amount': latest['approved_amount'],
        'latest_requested_at': latest['requested_at'] ?? latest['created_at'],
      });
    }

    return result;
  }

  final creditRequestCancelLoading = false.obs;
  final creditRequestCancelError = RxnString();

  Future<bool> cancelCreditRequest({
    required int requestId,
  }) async {
    if (requestId <= 0 || creditRequestCancelLoading.value) {
      return false;
    }

    creditRequestCancelLoading.value = true;
    creditRequestCancelError.value = null;

    try {
      final response = await _repository.cancelCreditRequest(
        requestId: requestId,
      );

      if (response['success'] != true) {
        throw StateError(
          response['message']?.toString() ?? 'Failed to cancel credit request.',
        );
      }

      final rawData = response['data'];

      if (rawData is! Map) {
        throw const FormatException(
          'Invalid cancel credit request response.',
        );
      }

      final updatedRequest = Map<String, dynamic>.from(rawData);

      // Update the detail screen immediately with the API response.
      creditRequestDetail.value = updatedRequest;

      // Update the local request list if this request is already loaded.
      final index = creditRequests.indexWhere(
        (item) => item['id']?.toString() == requestId.toString(),
      );

      if (index != -1) {
        creditRequests[index] = {
          ...creditRequests[index],
          ...updatedRequest,
        };
      }

      // Reload the list and summary so vendor totals and statuses stay current.
      await refreshCreditRequests();

      return true;
    } catch (error) {
      creditRequestCancelError.value = error.toString();
      return false;
    } finally {
      creditRequestCancelLoading.value = false;
    }
  }
  // Add these wallet observables and methods inside your existing SellerCreditController.
// Reuses your existing _creditMapList() helper.

  // -----------------------------------------------------
// CREDIT WALLETS
// -----------------------------------------------------
  final creditWallets = <Map<String, dynamic>>[].obs;
  final creditWalletSummary = Rxn<Map<String, dynamic>>();
  final creditWalletsLoading = false.obs;
  final creditWalletsError = RxnString();

  final creditWalletDetail = Rxn<Map<String, dynamic>>();
  final creditWalletDetailLoading = false.obs;
  final creditWalletDetailError = RxnString();

  final creditWalletTransactions = <Map<String, dynamic>>[].obs;
  final creditWalletTransactionsLoading = false.obs;
  final creditWalletTransactionsError = RxnString();

  final creditWalletStatements = <Map<String, dynamic>>[].obs;
  final creditWalletStatementsLoading = false.obs;
  final creditWalletStatementsError = RxnString();

  int _creditWalletListGeneration = 0;
  int _creditWalletDetailGeneration = 0;
  int _creditWalletTransactionsGeneration = 0;

  Future<void> loadCreditWallets() async {
    final generation = ++_creditWalletListGeneration;
    creditWalletsLoading.value = true;
    creditWalletsError.value = null;

    try {
      final response = await _repository.fetchCreditWallets();
      if (generation != _creditWalletListGeneration) return;

      final rawData = response['data'];
      if (rawData is! List) {
        throw const FormatException('Invalid credit wallets response.');
      }

      creditWallets.assignAll(_creditMapList(rawData));

      final rawSummary = response['summary'];
      creditWalletSummary.value =
          rawSummary is Map ? Map<String, dynamic>.from(rawSummary) : null;
    } catch (error) {
      if (generation == _creditWalletListGeneration) {
        creditWalletsError.value = error.toString();
      }
    } finally {
      if (generation == _creditWalletListGeneration) {
        creditWalletsLoading.value = false;
      }
    }
  }

  Future<void> loadCreditWalletDetail({
    required String vendorId,
    String? creditType,
  }) async {
    if (vendorId.trim().isEmpty) {
      creditWalletDetailError.value = 'Vendor ID is required.';
      return;
    }

    final generation = ++_creditWalletDetailGeneration;
    creditWalletDetailLoading.value = true;
    creditWalletDetailError.value = null;
    creditWalletDetail.value = null;
    creditWalletTransactions.clear();
    creditWalletTransactionsError.value = null;

    Map<String, dynamic>? loadedDetail;

    try {
      final response = await _repository.fetchCreditWalletDetail(
        vendorId: vendorId,
        creditType: creditType,
      );

      if (generation != _creditWalletDetailGeneration) return;

      final rawData = response['data'];
      if (rawData is! Map) {
        throw const FormatException('Invalid credit wallet detail response.');
      }

      loadedDetail = Map<String, dynamic>.from(rawData);
      creditWalletDetail.value = loadedDetail;

      // Detail endpoint already includes transactions; keep them as a fallback.
      creditWalletTransactions.assignAll(
        _creditMapList(loadedDetail['transactions']),
      );
    } catch (error) {
      if (generation == _creditWalletDetailGeneration) {
        creditWalletDetailError.value = error.toString();
      }
    } finally {
      if (generation == _creditWalletDetailGeneration) {
        creditWalletDetailLoading.value = false;
      }
    }

    // Also call the dedicated transactions endpoint requested for this screen.
    // On success it replaces the fallback transactions from the detail response.
    if (loadedDetail != null && generation == _creditWalletDetailGeneration) {
      await loadCreditWalletTransactions(vendorId: vendorId, perPage: 20);
    }
  }

  Future<void> loadCreditWalletTransactions({
    required String vendorId,
    String? transactionType,
    int perPage = 20,
  }) async {
    final generation = ++_creditWalletTransactionsGeneration;
    creditWalletTransactionsLoading.value = true;
    creditWalletTransactionsError.value = null;

    try {
      final response = await _repository.fetchCreditWalletTransactions(
        vendorId: vendorId,
        transactionType: transactionType,
        perPage: perPage,
      );

      if (generation != _creditWalletTransactionsGeneration) return;

      final rawData = response['data'];
      if (rawData is! List) {
        throw const FormatException(
            'Invalid credit wallet transactions response.');
      }

      creditWalletTransactions.assignAll(_creditMapList(rawData));
    } catch (error) {
      if (generation == _creditWalletTransactionsGeneration) {
        creditWalletTransactionsError.value = error.toString();
        // Do not clear the fallback transactions returned by the detail endpoint.
      }
    } finally {
      if (generation == _creditWalletTransactionsGeneration) {
        creditWalletTransactionsLoading.value = false;
      }
    }
  }

  Future<bool> loadCreditWalletStatements({
    required String vendorId,
    int perPage = 12,
  }) async {
    creditWalletStatementsLoading.value = true;
    creditWalletStatementsError.value = null;
    creditWalletStatements.clear();

    try {
      final response = await _repository.fetchCreditWalletStatements(
        vendorId: vendorId,
        perPage: perPage,
      );

      final rawData = response['data'];
      if (rawData is! List) {
        throw const FormatException(
            'Invalid credit wallet statements response.');
      }

      creditWalletStatements.assignAll(_creditMapList(rawData));
      return true;
    } catch (error) {
      creditWalletStatementsError.value = error.toString();
      return false;
    } finally {
      creditWalletStatementsLoading.value = false;
    }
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
