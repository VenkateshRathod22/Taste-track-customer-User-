// import 'package:get/get.dart';

// import '../../../core/auth/session_store.dart';
// import '../../../core/network/api_client.dart';

// class SellerCreditRepository extends GetxService {
//   SellerCreditRepository({ApiClient? apiClient})
//       : _api = apiClient ?? ApiClient();

//   final ApiClient _api;

//   Future<Map<String, dynamic>> createCreditRequest({
//     required String vendorId,
//     required String creditsType,
//     required int amount,
//     String? remarks,
//   }) async {
//     final session = Get.find<SessionStore>();
//     final token = session.accessToken;

//     if (token == null || token.isEmpty) {
//       throw StateError('Customer is not authenticated.');
//     }

//     // Synchronize the latest access token.
//     _api.setToken(token);

//     final body = <String, dynamic>{
//       'vendor_id': vendorId,
//       'credits_type': creditsType,
//       'amount': amount,
//       if (remarks != null && remarks.trim().isNotEmpty)
//         'remarks': remarks.trim(),
//     };

//     return _api.post(
//       '/api/credit-requests',
//       body: body,
//       auth: true,
//     );
//   }
// }
import 'package:get/get.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/network/api_client.dart';

class SellerCreditRepository extends GetxService {
  SellerCreditRepository({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  Future<void> _syncToken() async {
    final session = Get.find<SessionStore>();
    final token = session.accessToken;

    if (token == null || token.isEmpty) {
      throw StateError('Customer is not authenticated.');
    }

    _api.setToken(token);
  }

  // -------------------------------------------------
  // CREDIT REQUEST
  // -------------------------------------------------

  Future<Map<String, dynamic>> createCreditRequest({
    required String vendorId,
    required String creditsType,
    required int amount,
    String? remarks,
  }) async {
    await _syncToken();

    final body = <String, dynamic>{
      'vendor_id': vendorId,
      'credits_type': creditsType,
      'amount': amount,
      if (remarks != null && remarks.trim().isNotEmpty)
        'remarks': remarks.trim(),
    };

    return _api.post(
      '/api/credit-requests',
      body: body,
      auth: true,
    );
  }

  // -------------------------------------------------
  // GLOBAL + SINGLE VENDOR KYC STATUS
  // -------------------------------------------------

  Future<Map<String, dynamic>> fetchCreditKycStatus({
    String? vendorId,
  }) async {
    await _syncToken();

    final path = vendorId == null || vendorId.trim().isEmpty
        ? '/api/credit-kyc/status'
        : '/api/credit-kyc/status/${Uri.encodeComponent(vendorId.trim())}';

    return _api.get(
      path,
      auth: true,
    );
  }

  /// Fetch global KYC status and vendor request data.
  Future<Map<String, dynamic>> fetchAllVendorKycStatus() {
    return fetchCreditKycStatus();
  }

  /// Fetch an individual vendor's KYC status.
  Future<Map<String, dynamic>> fetchVendorKycStatus({
    required String vendorId,
  }) {
    return fetchCreditKycStatus(vendorId: vendorId);
  }

  Future<Map<String, dynamic>> fetchCreditRequests({
    String? status,
    String? vendorId,
    String? creditType,
    int page = 1,
    int perPage = 20,
  }) async {
    await _syncToken();

    final query = <String, String>{
      'page': '$page',
      'per_page': '${perPage.clamp(1, 50)}',
      if (status != null && status.isNotEmpty) 'status': status,
      if (vendorId != null && vendorId.isNotEmpty) 'vendor_id': vendorId,
      if (creditType != null && creditType.isNotEmpty)
        'credit_type': creditType,
    };

    return _api.get(
      '/api/credit-requests',
      query: query,
      auth: true,
    );
  }

  Future<Map<String, dynamic>> fetchCreditRequestDetail({
    required int requestId,
  }) async {
    await _syncToken();

    return _api.get(
      '/api/credit-requests/$requestId',
      auth: true,
    );
  }

  Future<Map<String, dynamic>> cancelCreditRequest({
    required int requestId,
  }) async {
    if (requestId <= 0) {
      throw ArgumentError.value(requestId, 'requestId');
    }

    await _syncToken();

    return _api.post(
      '/api/credit-requests/$requestId/cancel',
      auth: true,
    );
  }
}
