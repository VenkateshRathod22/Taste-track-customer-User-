import 'package:get/get.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../data/prescription_repository.dart';
import '../models/prescription.dart';

/// One prescription: review status, pages, the pharmacy's quote and the
/// orders it was used for. Accepting the quote opens the quote checkout.
class PrescriptionStatusController extends GetxController {
  PrescriptionStatusController({PrescriptionRepository? repository})
      : _repository = repository ?? Get.find<PrescriptionRepository>();

  final PrescriptionRepository _repository;

  final prescriptionId = int.tryParse(Get.parameters['id'] ?? '') ?? 0;

  final prescription = Rxn<Prescription>();
  final isLoading = true.obs;
  final isDeclining = false.obs;

  /// Why the prescription couldn't be loaded — shown with Retry.
  final loadError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    loadError.value = '';
    try {
      prescription.value = await _repository.show(prescriptionId);
    } on ApiException catch (e) {
      loadError.value = e.message;
    } catch (_) {
      loadError.value = l10n.rxStatusLoadError;
    } finally {
      isLoading.value = false;
    }
  }

  /// Returns an error message, or null when the quote was declined.
  Future<String?> declineQuote() async {
    if (isDeclining.value) return null;
    isDeclining.value = true;
    try {
      prescription.value = await _repository.declineQuote(prescriptionId);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return l10n.rxActionFailed;
    } finally {
      isDeclining.value = false;
    }
  }
}
