import 'package:get/get.dart';

import '../../../core/auth/auth_repository.dart';
import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/models/phone_verification_session.dart';
import '../../../core/utils/phone_number.dart';

/// Settings → Sign-in methods: add Google / Apple / a phone number to the
/// account that is signed in, instead of creating a second account by
/// signing in with them (POST /api/auth/link, docs/ACCOUNT_DELETION.md).
class SignInMethodsController extends GetxController {
  AuthRepository get _auth => Get.find<AuthRepository>();

  final providers = <String>[].obs;
  final busy = ''.obs;
  final errorMessage = ''.obs;
  final infoMessage = ''.obs;
  final phoneInput = ''.obs;
  final otpCode = ''.obs;
  final phoneSession = Rxn<PhoneVerificationSession>();

  bool get appleAvailable => _auth.appleSignInAvailable;
  bool has(String provider) => providers.contains(provider);

  @override
  void onInit() {
    super.onInit();
    _refreshProviders();
  }

  void _refreshProviders() => providers.assignAll(_auth.signInProviders);

  Future<void> linkGoogle() => _run('google.com', _auth.linkGoogle);

  Future<void> linkApple() => _run('apple.com', _auth.linkApple);

  /// The typed number in E.164: "+92 0300 1234567" → +923001234567. A number
  /// without a country code is read in the market's country.
  String? get _phoneE164 {
    final raw = phoneInput.value.trim();
    if (raw.isEmpty) return null;
    final market = Get.isRegistered<AppConfigController>()
        ? Get.find<AppConfigController>().market
        : null;
    final dial = (market?.phonePrefix ?? '').replaceAll(RegExp(r'\D'), '');
    if (raw.startsWith('+') || raw.startsWith('00')) {
      final digits =
          raw.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp(r'^00'), '');
      return digits.length >= 8 ? '+$digits' : null;
    }
    if (dial.isEmpty) return null;
    final national = PhoneNumberInput.nationalDigits(raw,
        dialCode: dial, expectedDigits: market?.phoneDigits);
    return PhoneNumberInput.isValid(national,
            dialCode: dial, expectedDigits: market?.phoneDigits)
        ? PhoneNumberInput.e164(national, dialCode: dial)
        : null;
  }

  Future<void> sendPhoneCode() async {
    final phone = _phoneE164;
    if (phone == null) {
      errorMessage.value = l10n.authErrorInvalidPhoneGeneric;
      return;
    }
    await _run('phone', () async {
      final session = await _auth.startPhoneLink(phone);
      if (session == null) return _auth.finishPhoneLink();
      phoneSession.value = session;
      return null;
    });
  }

  Future<void> confirmPhoneCode() async {
    final session = phoneSession.value;
    if (session == null || otpCode.value.length != 6) return;
    await _run(
        'phone',
        () => _auth.confirmPhoneLink(
            verificationId: session.verificationId, smsCode: otpCode.value));
  }

  Future<void> _run(String provider, Future<Object?> Function() action) async {
    if (busy.value.isNotEmpty) return;
    busy.value = provider;
    errorMessage.value = '';
    infoMessage.value = '';
    try {
      final result = await action();
      // null = still waiting for the SMS code.
      if (result != null) {
        phoneSession.value = null;
        otpCode.value = '';
        infoMessage.value = l10n.signInMethodAdded;
      }
    } catch (error) {
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      busy.value = '';
      _refreshProviders();
    }
  }
}
