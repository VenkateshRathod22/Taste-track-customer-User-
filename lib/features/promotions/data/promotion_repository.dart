import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../models/promotion_detail.dart';

class PromotionRepository extends GetxService {
  PromotionRepository({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  Future<PromotionDetail> fetchPromotion(int id) async {
    final response = await _api.get('/api/promotions/$id');
    final data = response['data'] as Map<String, dynamic>? ?? {};
    return PromotionDetail.fromJson(data);
  }
}
