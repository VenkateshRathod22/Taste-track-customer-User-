import 'package:get/get.dart';
import 'package:rapidmart_customer/features/home/model/hoome_banner_model.dart';

import '../../../core/network/api_client.dart';

class HomeRepository extends GetxService {
  HomeRepository({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  /// Fetch promotional banners for a placement.
  ///
  /// GET /api/banners?placement=home_hero
  Future<List<HomeBanner>> fetchBanners({
    String placement = 'home_hero',
  }) async {
    final response = await _api.get(
      '/api/banners',
      query: {
        'placement': placement,
      },
      auth: false,
    );

    final data = response['data'];

    if (data is! List) {
      return const [];
    }

    final banners = data
        .whereType<Map>()
        .map(
          (item) => HomeBanner.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .where(
          (banner) => banner.imageUrl.trim().isNotEmpty,
        )
        .toList()
      ..sort(
        (a, b) => a.sortOrder.compareTo(b.sortOrder),
      );

    return banners;
  }

  /// Home hero banners.
  Future<List<HomeBanner>> fetchHomeBanners() {
    return fetchBanners(placement: 'home_hero');
  }
}
