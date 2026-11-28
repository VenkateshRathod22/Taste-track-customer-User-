import 'dart:typed_data';

import 'package:get/get.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/network/api_client.dart';
import '../models/prescription.dart';

/// One file picked and uploaded for a prescription: the stable private
/// [path] is what gets sent back to the server (never the signed URL).
typedef UploadedPrescriptionFile = ({String path, String? mimeType});

/// The customer's prescriptions (docs/PRESCRIPTIONS.md).
class PrescriptionRepository extends GetxService {
  PrescriptionRepository({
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

  /// Uploads one page and returns its stable stored path.
  Future<String> uploadFile(Uint8List bytes, String filename) async {
    final uploaded =
        await _client.uploadPrivateFile(bytes, filename, 'prescriptions');
    return uploaded.path;
  }

  /// Upload a prescription. [kind] `quote` asks a pharmacy — [pharmacyId],
  /// or any nearby pharmacy when null — to build an order from it.
  Future<Prescription> submit({
    required List<UploadedPrescriptionFile> files,
    String kind = 'quote',
    int? patientId,
    int? pharmacyId,
    int? addressId,
    String? notes,
  }) async {
    final response = await _client.post(
      '/api/prescriptions',
      auth: true,
      body: {
        'kind': kind,
        if (patientId != null) 'patient_id': patientId,
        if (pharmacyId != null) 'seller_profile_id': pharmacyId,
        if (addressId != null) 'address_id': addressId,
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        'files': files
            .map((f) => {
                  'path': f.path,
                  if (f.mimeType != null) 'mime_type': f.mimeType,
                })
            .toList(),
      },
    );

    return Prescription.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }

  Future<Prescription> show(int id) async {
    final response = await _client.get('/api/prescriptions/$id', auth: true);
    return Prescription.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }

  /// Every prescription the customer has sent, newest first.
  Future<List<Prescription>> list() async {
    final response = await _client.get('/api/prescriptions', auth: true);
    return _parseList(response);
  }

  /// Prescriptions that can cover a cart now (checkout picker): approved and
  /// in date with uses left, or still awaiting review. [pharmacyId] leaves
  /// out ones tied to another pharmacy.
  Future<List<Prescription>> listUsable({int? pharmacyId}) async {
    final response = await _client.get(
      '/api/prescriptions',
      auth: true,
      query: {
        'usable': '1',
        if (pharmacyId != null) 'seller_profile_id': '$pharmacyId',
      },
    );
    return _parseList(response);
  }

  Future<Prescription> declineQuote(int id) async {
    final response =
        await _client.post('/api/prescriptions/$id/quote/decline', auth: true);
    return Prescription.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }

  /// Pharmacies serving the customer's (default) address.
  Future<List<PharmacyOption>> pharmacies({int? addressId}) async {
    final response = await _client.get(
      '/api/prescriptions/pharmacies',
      auth: true,
      query: {if (addressId != null) 'address_id': '$addressId'},
    );
    final data = Map<String, dynamic>.from(response['data'] as Map);
    return (data['pharmacies'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => PharmacyOption.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  List<Prescription> _parseList(Map<String, dynamic> response) {
    return (response['data'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => Prescription.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}

/// The registered MIME type for a picked file (cameras and file pickers say
/// `image/jpg`, which isn't one).
String prescriptionMimeFor(String filename, {String? reported}) {
  final r = reported?.toLowerCase();
  if (r == 'image/jpg' || r == 'image/pjpeg') return 'image/jpeg';
  if (r != null && r.isNotEmpty && r != 'application/octet-stream') return r;
  final ext = filename.split('.').last.toLowerCase();
  return switch (ext) {
    'jpg' || 'jpeg' => 'image/jpeg',
    'png' => 'image/png',
    'webp' => 'image/webp',
    'heic' => 'image/heic',
    'pdf' => 'application/pdf',
    _ => 'image/jpeg',
  };
}
