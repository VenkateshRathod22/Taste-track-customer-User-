import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';

/// Picks the shopper's photo (camera or gallery) and hands it to the
/// analyzing screen. Cancelling the picker simply leaves them here.
class SnapCaptureController extends GetxController {
  final isCapturing = false.obs;

  /// Localized, user-facing reason the last pick failed; empty when fine.
  final error = ''.obs;

  final ImagePicker _picker = ImagePicker();

  Future<void> captureFromCamera() => _pickAndContinue(ImageSource.camera);

  Future<void> pickFromGallery() => _pickAndContinue(ImageSource.gallery);

  void clearError() => error.value = '';

  Future<void> _pickAndContinue(ImageSource source) async {
    if (isCapturing.value) return;

    isCapturing.value = true;
    error.value = '';

    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 82,
        preferredCameraDevice: CameraDevice.rear,
      );

      // Cancelled: stay on the capture screen, no message.
      if (file == null) return;

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        error.value = l10n.snapReadFailed;
        return;
      }

      AppNav.toSnapAnalyzing(
        imageBytes: bytes,
        mimeType: _mimeFor(file),
      );
    } on PlatformException catch (e) {
      error.value = _messageFor(e, source);
    } catch (_) {
      error.value = source == ImageSource.camera
          ? l10n.snapCameraUnavailable
          : l10n.snapReadFailed;
    } finally {
      isCapturing.value = false;
    }
  }

  String _messageFor(PlatformException e, ImageSource source) {
    final code = e.code.toLowerCase();
    if (code.contains('camera_access_denied')) return l10n.snapCameraDenied;
    if (code.contains('photo_access_denied')) return l10n.snapGalleryDenied;
    if (code.contains('access_denied') || code.contains('permission')) {
      return source == ImageSource.camera
          ? l10n.snapCameraDenied
          : l10n.snapGalleryDenied;
    }
    return source == ImageSource.camera
        ? l10n.snapCameraUnavailable
        : l10n.snapReadFailed;
  }

  String _mimeFor(XFile file) {
    // The API accepts jpeg/png/webp only; the picker re-encodes resized
    // images, so anything else is treated as jpeg.
    const accepted = {'image/jpeg', 'image/png', 'image/webp'};
    final declared = file.mimeType;
    if (declared != null && accepted.contains(declared)) return declared;
    final lower = file.path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }
}
