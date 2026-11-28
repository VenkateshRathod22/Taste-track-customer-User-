import 'package:get/get.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/network/api_client.dart';
import '../models/patient.dart';

class PatientRepository extends GetxService {
  PatientRepository({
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

  Future<List<Patient>> list() async {
    final response = await _client.get('/api/patients', auth: true);
    final data = (response['data'] as List? ?? const []);
    return data
        .map((item) => Patient.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<Patient> create({
    required String name,
    String? relation,
    String? dob,
    String? gender,
    String? phone,
  }) async {
    final response = await _client.post(
      '/api/patients',
      auth: true,
      body: {
        'name': name,
        if (relation != null) 'relation': relation,
        if (dob != null) 'dob': dob,
        if (gender != null) 'gender': gender,
        if (phone != null) 'phone': phone,
      },
    );

    return Patient.fromJson(Map<String, dynamic>.from(response['data'] as Map));
  }

  /// `PATCH /api/patients/{id}` — only the fields given change.
  Future<Patient> update(int id, {String? name, String? relation}) async {
    final response = await _client.patch(
      '/api/patients/$id',
      auth: true,
      body: {
        if (name != null) 'name': name,
        if (relation != null) 'relation': relation,
      },
    );
    return Patient.fromJson(Map<String, dynamic>.from(response['data'] as Map));
  }

  Future<void> delete(int id) =>
      _client.delete('/api/patients/$id', auth: true);
}
