import 'package:get/get.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../data/prescription_repository.dart';
import '../models/prescription.dart';

/// "My prescriptions" — everything the customer has uploaded, via
/// GET /api/prescriptions.
class PrescriptionListController extends GetxController {
  PrescriptionListController({PrescriptionRepository? repository})
      : _repository = repository ?? Get.find<PrescriptionRepository>();

  final PrescriptionRepository _repository;

  final prescriptions = <Prescription>[].obs;
  final isLoading = true.obs;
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
      prescriptions.assignAll(await _repository.list());
    } on ApiException catch (e) {
      loadError.value = e.message;
    } catch (_) {
      loadError.value = l10n.rxLoadError;
    } finally {
      isLoading.value = false;
    }
  }
}
