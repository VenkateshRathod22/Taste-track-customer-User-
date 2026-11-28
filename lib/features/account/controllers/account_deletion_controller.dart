import 'package:get/get.dart';

import '../../../core/models/phone_verification_session.dart';
import '../../../core/network/api_exception.dart';
import '../data/account_deletion.dart';

/// What [AccountDeletionController] needs from the outside world — the API,
/// Firebase re-authentication and the local sign-out — so the flow can be
/// tested without either.
abstract class AccountDeletionGateway {
  Future<AccountDeletionSummary> fetchSummary();

  Future<AccountDeletionSummary> requestDeletion({
    required bool forfeitWallet,
    String? reason,
  });

  Future<AccountDeletionSummary> cancelDeletion();

  /// An SMS session for phone accounts; null when Google / Apple
  /// re-authenticated in their own sheet.
  Future<PhoneVerificationSession?> startReauthentication();

  Future<void> confirmReauthentication(String verificationId, String smsCode);

  /// Local sign-out once the deletion is scheduled.
  Future<void> signOut();

  String describeError(Object error);
}

enum AccountDeletionStage {
  /// What goes, what stays, blockers, "type DELETE".
  review,

  /// Waiting for the SMS code that proves it's the owner.
  code,

  /// Scheduled; the app signs out.
  scheduled,
}

/// Delete account: review → (re-auth) → request → sign out. A request
/// already waiting out its grace period shows its date and "Cancel
/// deletion" instead. docs/ACCOUNT_DELETION.md.
class AccountDeletionController extends GetxController {
  AccountDeletionController(
    this._gateway, {
    required this.confirmWord,
    this.onScheduled,
  });

  final AccountDeletionGateway _gateway;

  /// What the customer has to type to arm the button ("DELETE").
  final String confirmWord;

  /// Navigation after the request is scheduled and the session cleared.
  final void Function(AccountDeletionSummary summary)? onScheduled;

  final summary = Rxn<AccountDeletionSummary>();
  final isLoading = true.obs;
  final loadError = ''.obs;
  final stage = AccountDeletionStage.review.obs;
  final confirmText = ''.obs;
  final walletConsent = false.obs;
  final reason = ''.obs;
  final otpCode = ''.obs;
  final isSubmitting = false.obs;
  final errorMessage = ''.obs;

  PhoneVerificationSession? _session;

  bool get confirmMatches =>
      confirmText.value.trim().toUpperCase() ==
      confirmWord.trim().toUpperCase();

  /// Every condition for the destructive button.
  bool get canSubmit {
    final current = summary.value;
    if (current == null || current.pending || !current.canDelete) return false;
    if (current.wallet != null && !walletConsent.value) return false;
    return confirmMatches && !isSubmitting.value;
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    loadError.value = '';
    try {
      summary.value = await _gateway.fetchSummary();
    } catch (error) {
      loadError.value = _gateway.describeError(error);
    } finally {
      isLoading.value = false;
    }
  }

  /// Re-authenticates, then asks the server. Phone accounts stop at the
  /// code stage first.
  Future<void> submit() async {
    if (!canSubmit) return;
    isSubmitting.value = true;
    errorMessage.value = '';
    try {
      final session = await _gateway.startReauthentication();
      if (session != null) {
        _session = session;
        otpCode.value = '';
        stage.value = AccountDeletionStage.code;
        return;
      }
      await _request();
    } catch (error) {
      errorMessage.value = _gateway.describeError(error);
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> confirmCode() async {
    final session = _session;
    if (isSubmitting.value || session == null || otpCode.value.length != 6) {
      return;
    }
    isSubmitting.value = true;
    errorMessage.value = '';
    try {
      await _gateway.confirmReauthentication(
          session.verificationId, otpCode.value);
      await _request();
    } catch (error) {
      errorMessage.value = _gateway.describeError(error);
    } finally {
      isSubmitting.value = false;
    }
  }

  void backToReview() {
    _session = null;
    otpCode.value = '';
    errorMessage.value = '';
    stage.value = AccountDeletionStage.review;
  }

  Future<void> _request() async {
    try {
      final result = await _gateway.requestDeletion(
        forfeitWallet: walletConsent.value,
        reason: reason.value,
      );
      summary.value = result;
      stage.value = AccountDeletionStage.scheduled;
      await _gateway.signOut();
      onScheduled?.call(result);
    } on ApiException catch (error) {
      stage.value = AccountDeletionStage.review;
      // Something changed since the screen loaded (an order was placed,
      // money arrived): show the server's current picture.
      if (error.code == 'deletion_blocked' ||
          error.code == 'wallet_forfeit_required') {
        try {
          summary.value = await _gateway.fetchSummary();
        } catch (_) {}
        if (error.code == 'wallet_forfeit_required') {
          walletConsent.value = false;
        }
      }
      rethrow;
    }
  }

  /// Keeps the account (during the grace period).
  Future<void> cancelPending() async {
    if (isSubmitting.value) return;
    isSubmitting.value = true;
    errorMessage.value = '';
    try {
      summary.value = await _gateway.cancelDeletion();
      confirmText.value = '';
      walletConsent.value = false;
    } catch (error) {
      errorMessage.value = _gateway.describeError(error);
    } finally {
      isSubmitting.value = false;
    }
  }
}
