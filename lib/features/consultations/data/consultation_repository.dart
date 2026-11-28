import 'package:get/get.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/network/api_client.dart';
import '../models/consultation.dart';

class ConsultationRepository extends GetxService {
  ConsultationRepository({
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

  /// Books a consultation. Booking the same doctor (and patient) again while
  /// an earlier booking is unpaid returns that booking — the server resumes
  /// it, so an app restart mid-payment never books twice.
  Future<Consultation> book(
      {required int doctorProfileId, int? patientId}) async {
    final response = await _client.post(
      '/api/consultations',
      auth: true,
      body: {
        'doctor_profile_id': doctorProfileId,
        if (patientId != null) 'patient_id': patientId,
      },
    );

    return Consultation.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }

  /// The customer's consultations, newest first. [status] filters, e.g.
  /// `pending_payment` for unpaid bookings to resume.
  Future<({List<Consultation> items, bool hasMore})> list(
      {String? status, int page = 1}) async {
    final response = await _client.get(
      '/api/consultations',
      auth: true,
      query: {
        if (status != null) 'status': status,
        'page': '$page',
      },
    );
    final items = (response['data'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => Consultation.fromJson(Map<String, dynamic>.from(item)))
        .toList();
    final meta = response['meta'];
    final lastPage = meta is Map ? (meta['last_page'] as int? ?? 1) : 1;
    return (items: items, hasMore: page < lastPage);
  }

  Future<Consultation> show(int id) async {
    final response = await _client.get('/api/consultations/$id', auth: true);
    return Consultation.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }

  /// Gives up on an unpaid booking.
  Future<Consultation> cancel(int id) async {
    final response =
        await _client.post('/api/consultations/$id/cancel', auth: true);
    return Consultation.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }

  /// Returns the chat conversation id once the consultation is paid.
  Future<int> openChat(int consultationId) async {
    final response = await _client
        .get('/api/consultations/$consultationId/chat', auth: true);
    final data = Map<String, dynamic>.from(response['data'] as Map);
    return data['id'] as int;
  }
}
