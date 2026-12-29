import 'package:get/get.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/network/api_client.dart';

class SellerCreditRepository extends GetxService {
  SellerCreditRepository({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  Future<Map<String, dynamic>> createCreditRequest({
    required String vendorId,
    required String creditsType,
    required int amount,
    String? remarks,
  }) async {
    final session = Get.find<SessionStore>();
    final token = session.accessToken;

    if (token == null || token.isEmpty) {
      throw StateError('Customer is not authenticated.');
    }

    // Synchronize the latest access token.
    _api.setToken(token);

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
}
