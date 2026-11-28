import 'dart:convert';
import 'dart:typed_data';

import 'package:get/get.dart';

import '../../../core/catalog/zone_repository.dart';
import '../../../core/network/api_client.dart';
import '../models/visual_search_result.dart';

class VisualSearchRepository extends GetxService {
  VisualSearchRepository({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  Future<VisualSearchResult> search({
    required Uint8List imageBytes,
    String mimeType = 'image/jpeg',
    int limit = 20,
    bool inStock = true,
    double? maxPrice,
  }) async {
    final zoneId = Get.isRegistered<ZoneRepository>()
        ? Get.find<ZoneRepository>().activeZone?.id
        : null;
    final response = await _api.post(
      '/api/ai/visual-search',
      // Signed-in customers' searches are logged against them.
      auth: true,
      body: {
        'image': base64Encode(imageBytes),
        'mime_type': mimeType,
        'limit': limit,
        'filters': {
          'in_stock': inStock,
          if (maxPrice != null) 'max_price': maxPrice,
          if (zoneId != null) 'zone_id': zoneId,
        },
      },
    );

    final data = response['data'];
    if (data is! Map) {
      throw Exception('Invalid visual search response');
    }

    return VisualSearchResult.fromJson(
      Map<String, dynamic>.from(data),
      thumbnailBytes: imageBytes,
    );
  }
}
