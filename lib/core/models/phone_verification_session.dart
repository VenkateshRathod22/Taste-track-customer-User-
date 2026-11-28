import '../../core/models/auth_user.dart';

class PhoneVerificationSession {
  const PhoneVerificationSession({
    required this.verificationId,
    required this.phoneE164,
    required this.phoneMasked,
    this.resendToken,
  });

  final String verificationId;
  final String phoneE164;
  final String phoneMasked;
  final int? resendToken;
}

class PhoneVerificationResult {
  const PhoneVerificationResult.session(this.session)
      : autoVerified = false,
        user = null;

  const PhoneVerificationResult.autoVerified()
      : session = null,
        autoVerified = true,
        user = null;

  const PhoneVerificationResult.completed(this.user)
      : session = null,
        autoVerified = false;

  final PhoneVerificationSession? session;
  final bool autoVerified;
  final AuthUser? user;

  bool get isCompleted => user != null;
}
