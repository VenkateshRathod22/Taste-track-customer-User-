import 'package:get/get.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/network/api_client.dart';
import '../models/doctor_profile.dart';

class DoctorRepository extends GetxService {
  DoctorRepository({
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

  Future<List<DoctorProfile>> list(
      {String? specialty, bool? onlineNow, String? search}) async {
    final response = await _client.get(
      '/api/doctors',
      auth: true,
      query: {
        if (specialty != null && specialty != 'all') 'specialty': specialty,
        if (onlineNow == true) 'online_now': '1',
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );

    final data = (response['data'] as List? ?? const []);
    return data
        .map((item) =>
            DoctorProfile.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }
}
