import 'package:get/get.dart';

import '../../../core/network/api_client.dart';

class SellerCreditRepository extends GetxService {
  SellerCreditRepository({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  Future<Map<String, dynamic>> createCreditRequest({
    required int vendorId,
    required String creditsType,
    required int amount,
    String? remarks,
  }) {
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
