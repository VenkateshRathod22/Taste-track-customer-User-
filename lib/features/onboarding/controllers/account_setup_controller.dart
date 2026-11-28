import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/auth/auth_gate.dart';
import '../../../core/auth/auth_repository.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/routes/app_routes.dart';
import '../../engagement/data/referral_repository.dart';

/// Profile form. Runs once at sign-up and again, in edit mode, from the
/// profile tab's pencil (`arguments: {'edit': true}`).
class AccountSetupController extends GetxController {
  final name = TextEditingController();
  final email = TextEditingController();

  /// A friend's invite code (sign-up only; pre-filled from an `/r/{code}`
  /// link — docs/ENGAGEMENT.md §Referrals). Optional.
  final referralCode = TextEditingController();
  final referralError = ''.obs;
  bool _referralApplied = false;
  final isLoading = false.obs;
  final isUploadingPhoto = false.obs;
  final errorMessage = ''.obs;
  final avatarUrl = RxnString();

  final _picker = ImagePicker();

  late final bool isEdit;

  AuthRepository get _auth => Get.find<AuthRepository>();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    isEdit = args is Map && args['edit'] == true;
    final user = _auth.user;
    if (user != null) {
      // A brand-new phone account carries the server's placeholder
      // ("<Brand> User 1234"); ask for a real name instead of prefilling it.
      final placeholder =
          user.isNewUser && RegExp(r' User [A-Z0-9]{4}$').hasMatch(user.name);
      name.text = placeholder ? '' : user.name;
      email.text = user.email ?? '';
      avatarUrl.value = user.avatar;
    }
    referralCode.text = ReferralRepository.maybe?.pendingCode ?? '';
  }

  /// Whether to offer the referral field: first-time setup only.
  bool get showReferral => !isEdit && ReferralRepository.maybe != null;

  /// Redeems the typed code once; false (with [referralError]) when refused.
  Future<bool> _applyReferral() async {
    final code = referralCode.text.trim();
    final repo = ReferralRepository.maybe;
    if (!showReferral || _referralApplied || code.isEmpty || repo == null) {
      return true;
    }
    referralError.value = '';
    try {
      await repo.redeem(code);
      _referralApplied = true;
      return true;
    } on ApiException catch (e) {
      referralError.value = e.fieldErrors?['code']?.first ?? e.message;
      return false;
    } catch (_) {
      referralError.value = l10n.common2NetworkError;
      return false;
    }
  }

  Future<void> pickPhoto() async {
    if (isUploadingPhoto.value) return;
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        imageQuality: 85,
      );
      if (file == null) return;
      isUploadingPhoto.value = true;
      errorMessage.value = '';
      avatarUrl.value = await _auth.uploadAvatar(
        await file.readAsBytes(),
        file.name,
      );
    } catch (_) {
      errorMessage.value = l10n.profilePhotoFailed;
    } finally {
      isUploadingPhoto.value = false;
    }
  }

  Future<void> submit() async {
    final trimmedName = name.text.trim();
    if (trimmedName.isEmpty) {
      errorMessage.value = l10n.accountSetupErrorName;
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final trimmedEmail = email.text.trim();
      final hadEmail = _auth.user?.email?.isNotEmpty ?? false;
      final user = await _auth.updateProfile(
        name: trimmedName,
        email: trimmedEmail.isEmpty ? null : trimmedEmail,
        // Emptying the field removes the saved email instead of keeping it.
        clearEmail: trimmedEmail.isEmpty && hadEmail,
        avatar: avatarUrl.value != _auth.user?.avatar ? avatarUrl.value : null,
      );

      // A refused code keeps the customer here to fix or clear it; the
      // profile itself is already saved.
      if (!await _applyReferral()) return;

      if (isEdit) {
        AppNav.back();
        RapidToast.success(l10n.profileSaved);
      } else if (AuthGate.active) {
        // A new account made from a gate: back to where they were.
        await AuthGate.finish(user);
      } else if (!user.hasDefaultAddress) {
        AppNav.offNamed(AppRoutes.locationSetup);
      } else {
        AppNav.toMain();
      }
    } catch (error) {
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    name.dispose();
    email.dispose();
    referralCode.dispose();
    super.onClose();
  }
}
