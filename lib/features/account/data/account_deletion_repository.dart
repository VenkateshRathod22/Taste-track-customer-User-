import 'package:get/get.dart';

import '../../../core/auth/auth_repository.dart';
import '../../../core/auth/logout_action.dart';
import '../../../core/auth/session_store.dart';
import '../../../core/models/phone_verification_session.dart';
import '../../../core/network/api_client.dart';
import '../controllers/account_deletion_controller.dart';
import 'account_deletion.dart';

/// The real [AccountDeletionGateway]: `/api/account/delete-request` plus
/// Firebase re-authentication through [AuthRepository].
class AccountDeletionRepository implements AccountDeletionGateway {
  AccountDeletionRepository({
    AuthRepository? auth,
    SessionStore? sessionStore,
    ApiClient? apiClient,
  })  : _auth = auth ?? Get.find<AuthRepository>(),
        _sessionStore = sessionStore ?? Get.find<SessionStore>(),
        _api = apiClient ?? ApiClient();

  final AuthRepository _auth;
  final SessionStore _sessionStore;
  final ApiClient _api;

  ApiClient get _client {
    _api.setToken(_sessionStore.accessToken);
    return _api;
  }

  static const _path = '/api/account/delete-request';

  AccountDeletionSummary _parse(Map<String, dynamic> response) =>
      AccountDeletionSummary.fromJson(
          Map<String, dynamic>.from(response['data'] as Map));

  @override
  Future<AccountDeletionSummary> fetchSummary() async =>
      _parse(await _client.get(_path, auth: true));

  @override
  Future<AccountDeletionSummary> requestDeletion({
    required bool forfeitWallet,
    String? reason,
  }) async {
    final idToken = await _auth.freshIdToken();
    return _parse(await _client.post(_path, auth: true, body: {
      'id_token': idToken,
      'forfeit_wallet': forfeitWallet,
      if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
    }));
  }

  @override
  Future<AccountDeletionSummary> cancelDeletion() async {
    final summary = _parse(await _client.delete(_path, auth: true));
    // The profile banner reads deletion_scheduled_for from the user.
    try {
      await _auth.refreshUser();
    } catch (_) {}
    return summary;
  }

  @override
  Future<PhoneVerificationSession?> startReauthentication() =>
      _auth.startReauthentication();

  @override
  Future<void> confirmReauthentication(String verificationId, String smsCode) =>
      _auth.confirmReauthentication(
          verificationId: verificationId, smsCode: smsCode);

  @override
  Future<void> signOut() => signOutLocally();

  @override
  String describeError(Object error) => _auth.mapAuthError(error);
}
