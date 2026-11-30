import 'dart:async';
import 'dart:developer';

import 'package:circle_flags/circle_flags.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/auth/auth_gate.dart';
import '../../../core/auth/auth_repository.dart';
import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/models/auth_user.dart';
import '../../../core/models/phone_verification_session.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/phone_number.dart';
import '../../account/after_sign_in.dart';

class AuthNavigation {
  static void routeAfterAuth(AuthUser user) {
    runAfterSignIn(user);

    if (user.isNewUser) {
      AppNav.offNamed(AppRoutes.accountSetup);
      return;
    }

    // Opened by a gate (checkout, a heart…): back to where they were.
    if (AuthGate.active) {
      unawaited(AuthGate.finish(user));
      return;
    }

    if (!user.hasDefaultAddress) {
      AppNav.offNamed(AppRoutes.locationSetup);
      return;
    }

    AppNav.toMain();
  }
}

class AuthController extends GetxController {
  final phone = TextEditingController();
  final otpCode = ''.obs;
  final otpInputVersion = 0.obs;
  final stage = 'phone'.obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final phoneMasked = ''.obs;

  /// Neutral, non-error feedback such as "We sent you a new code."
  final infoMessage = ''.obs;

  /// Starts on the market's country rather than a hard-coded one.
  // final selectedCountry = _marketCountry().obs;
  final selectedCountry = Country.parse('IN').obs;

  /// Seconds until "Resend code" unlocks; 0 means it can be tapped.
  final resendSeconds = 0.obs;
  static const resendCooldown = 30;
  Timer? _resendTimer;

  PhoneVerificationSession? _session;

  // static Country _marketCountry() =>
  //     Country.tryParse(AppConfigController.currentCountryCode) ??
  //     Country.parse('US');

  /// "0:24" — the countdown shown next to the resend link.
  String get resendCountdownLabel {
    final seconds = resendSeconds.value;
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  AuthRepository get _auth => Get.find<AuthRepository>();

  /// The market's exact national length (bootstrap `market.phone.digits`),
  /// only while the picked country is the market's own.
  int? get _expectedDigits {
    if (!Get.isRegistered<AppConfigController>()) return null;
    final market = Get.find<AppConfigController>().market;
    return selectedCountry.value.countryCode == market.countryCode
        ? market.phoneDigits
        : null;
  }

  /// National number without trunk 0 or a repeated country code, so
  /// "0300 1234567" becomes +92 3001234567 rather than +92 03001234567.
  String get phoneDigits => PhoneNumberInput.nationalDigits(
        phone.text,
        dialCode: selectedCountry.value.phoneCode,
        expectedDigits: _expectedDigits,
      );

  bool get isValidPhone => PhoneNumberInput.isValid(
        phoneDigits,
        dialCode: selectedCountry.value.phoneCode,
        expectedDigits: _expectedDigits,
      );

  bool get _isUsOrCa {
    final code = selectedCountry.value.countryCode;
    return code == 'US' || code == 'CA';
  }

  String get phoneHint {
    if (_isUsOrCa) return '(555) 000-0000';
    return selectedCountry.value.example;
  }

  void pickCountry(BuildContext context) {
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      favorite: {
        'IN',
        AppConfigController.currentCountryCode,
        'US',
        'CA',
        'GB',
        'AU',
        'PK',
      }.toList(),
      customFlagBuilder: (country) => CircleFlag(
        country.countryCode.toLowerCase(),
        size: 24,
      ),
      countryListTheme: CountryListThemeData(
        bottomSheetHeight: MediaQuery.sizeOf(context).height * 0.85,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        backgroundColor: RapidColors.surface,
        textStyle: RapidTextStyles.body,
        searchTextStyle: RapidTextStyles.body,
        inputDecoration: InputDecoration(
          hintText: context.l10n.authSearchCountry,
          hintStyle: RapidTextStyles.body.copyWith(color: RapidColors.inkMuted),
          prefixIcon: PhosphorIcon(
            PhosphorIconsRegular.magnifyingGlass,
            color: RapidColors.inkMuted,
            size: 20,
          ),
          filled: true,
          fillColor: RapidColors.surface2,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: RapidColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: RapidColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: RapidColors.primary, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
      onSelect: (country) {
        selectedCountry.value = country;
        errorMessage.value = '';
      },
    );
  }

  Future<void> continueToOtp() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (isLoading.value) return;
    if (!isValidPhone) {
      errorMessage.value =
          l10n.authErrorInvalidPhone(selectedCountry.value.name);
      return;
    }

    log("Call -- continueToOtp -- ");

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await _auth.startPhoneVerification(
        phoneDigits: phoneDigits,
        countryCode: selectedCountry.value.phoneCode,
        onLateSignIn: _onLateSignIn,
        onLateError: _onLateError,
      );
      if (result.isCompleted && result.user != null) {
        AuthNavigation.routeAfterAuth(result.user!);
        return;
      }

      _session = result.session;
      phoneMasked.value = _session?.phoneMasked ?? '';
      infoMessage.value = '';
      stage.value = 'otp';
      _startResendCountdown();
    } catch (error) {
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      isLoading.value = false;
    }
  }

  /// Android read the SMS by itself after the code screen appeared.
  void _onLateSignIn(AuthUser user) {
    if (isClosed || stage.value != 'otp') return;
    _resendTimer?.cancel();
    AuthNavigation.routeAfterAuth(user);
  }

  void _onLateError(Object error) {
    if (isClosed || stage.value != 'otp') return;
    errorMessage.value = _auth.mapAuthError(error);
  }

  void backToPhone() {
    otpCode.value = '';
    otpInputVersion.value++;
    stage.value = 'phone';
    errorMessage.value = '';
    infoMessage.value = '';
    _resendTimer?.cancel();
    resendSeconds.value = 0;
  }

  void _startResendCountdown() {
    _resendTimer?.cancel();
    resendSeconds.value = resendCooldown;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendSeconds.value <= 1) {
        resendSeconds.value = 0;
        timer.cancel();
        return;
      }
      resendSeconds.value--;
    });
  }

  /// Sends a fresh SMS, reusing Firebase's resend token so the provider
  /// treats it as a resend of the same verification rather than a new one.
  Future<void> resendCode() async {
    if (isLoading.value || resendSeconds.value > 0) return;

    isLoading.value = true;
    errorMessage.value = '';
    infoMessage.value = '';

    try {
      final result = await _auth.startPhoneVerification(
        phoneDigits: phoneDigits,
        countryCode: selectedCountry.value.phoneCode,
        forceResendingToken: _session?.resendToken,
        onLateSignIn: _onLateSignIn,
        onLateError: _onLateError,
      );
      if (result.isCompleted && result.user != null) {
        AuthNavigation.routeAfterAuth(result.user!);
        return;
      }

      _session = result.session ?? _session;
      otpCode.value = '';
      otpInputVersion.value++;
      infoMessage.value = l10n.authCodeResent;
      _startResendCountdown();
    } catch (error) {
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      isLoading.value = false;
    }
  }

  void setOtpCode(String code) => otpCode.value = code;

  Future<void> verifyOtp() async {
    FocusManager.instance.primaryFocus?.unfocus();
    // onCompleted and the button can both fire for the same code.
    if (isLoading.value) return;
    final session = _session;
    if (session == null || otpCode.value.length != 6) {
      errorMessage.value = l10n.authErrorEnterOtp;
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';
    infoMessage.value = '';

    try {
      final user = await _auth.confirmPhoneVerification(
        verificationId: session.verificationId,
        smsCode: otpCode.value,
      );
      AuthNavigation.routeAfterAuth(user);
    } catch (error) {
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signInWithGoogle() async =>
      _socialSignIn(_auth.signInWithGoogle);

  Future<void> signInWithApple() async => _socialSignIn(_auth.signInWithApple);

  Future<void> _socialSignIn(Future<AuthUser> Function() signIn) async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final user = await signIn();
      AuthNavigation.routeAfterAuth(user);
    } catch (error) {
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    phone.dispose();
    super.onClose();
  }
}
