import '../network/api_client.dart';
import 'app_bootstrap.dart';

class BootstrapRepository {
  BootstrapRepository({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  /// Passing the zone lets the backend answer with that zone's market
  /// rather than the install default.
  Future<AppBootstrap> fetch({int? zoneId, bool auth = false}) async {
    final response = await _api.get(
      '/api/bootstrap',
      query: zoneId == null ? null : {'zone_id': '$zoneId'},
      auth: auth,
    );
    return AppBootstrap.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }
}
