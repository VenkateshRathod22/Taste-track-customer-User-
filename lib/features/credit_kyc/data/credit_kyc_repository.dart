import 'dart:typed_data';

import 'package:get/get.dart';

import '../../../core/auth/auth_repository.dart';
import '../../../core/network/api_client.dart';

class KycDocumentFile {
  const KycDocumentFile({
    required this.bytes,
    required this.filename,
  });

  final Uint8List bytes;
  final String filename;
}

class CreditKycRepository {
  CreditKycRepository({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  static const String _uploadFolder = 'credit-kyc';

  Future<String> _upload(KycDocumentFile file) async {
    final uploaded = await _api.uploadPrivateFile(
      file.bytes,
      file.filename,
      _uploadFolder,
    );

    if (uploaded.path.isEmpty) {
      throw Exception('File upload did not return a stored path.');
    }

    return uploaded.path;
  }

  Future<Map<String, dynamic>> submitKyc({
    required int vendorId,
    required KycDocumentFile aadhaarFront,
    required KycDocumentFile aadhaarBack,
    required KycDocumentFile panCard,
    KycDocumentFile? additional,
    String? aadhaarNumber,
    String? panNumber,
  }) async {
    // Sync the latest authenticated token before uploading.
    final token = Get.find<AuthRepository>().accessToken;

    if (token == null || token.isEmpty) {
      throw StateError('Please sign in before submitting KYC.');
    }

    _api.setToken(token);

    // Upload private documents first.
    final aadhaarFrontPath = await _upload(aadhaarFront);
    final aadhaarBackPath = await _upload(aadhaarBack);
    final panCardPath = await _upload(panCard);

    final additionalPath =
        additional == null ? null : await _upload(additional);

    // Submit the stored paths using the API's *_path alternative.
    final body = <String, dynamic>{
      'vendor_id': vendorId,
      'consent_accepted': 1,
      'aadhaar_front_path': aadhaarFrontPath,
      'aadhaar_back_path': aadhaarBackPath,
      'pan_card_path': panCardPath,
      if (additionalPath != null) 'additional_path': additionalPath,
      if (aadhaarNumber != null && aadhaarNumber.trim().isNotEmpty)
        'aadhaar_number': aadhaarNumber.trim(),
      if (panNumber != null && panNumber.trim().isNotEmpty)
        'pan_number': panNumber.trim().toUpperCase(),
    };

    final response = await _api.post(
      '/api/credit-kyc/submit',
      auth: true,
      body: body,
    );

    final data = response['data'];

    if (data is! Map) {
      throw const FormatException('Invalid KYC response.');
    }

    return Map<String, dynamic>.from(data);
  }
}
