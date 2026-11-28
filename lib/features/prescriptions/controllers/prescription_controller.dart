import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/routes/app_routes.dart';
import '../../patients/controllers/patient_controller.dart';
import '../data/prescription_repository.dart';
import '../models/prescription.dart';

class PickedPrescriptionFile {
  const PickedPrescriptionFile(
      {required this.bytes, required this.filename, this.mimeType});

  final Uint8List bytes;
  final String filename;
  final String? mimeType;
}

/// Picks prescription pages from the camera, gallery or files. Shared by the
/// upload screen and the checkout prescription step.
class PrescriptionFilePicker {
  PrescriptionFilePicker({ImagePicker? imagePicker})
      : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  Future<PickedPrescriptionFile?> camera() => _image(ImageSource.camera);

  Future<PickedPrescriptionFile?> gallery() => _image(ImageSource.gallery);

  Future<PickedPrescriptionFile?> file() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
      withData: true,
    );
    final file = result?.files.firstOrNull;
    if (file?.bytes == null) return null;
    return PickedPrescriptionFile(
      bytes: file!.bytes!,
      filename: file.name,
      mimeType: prescriptionMimeFor(file.name),
    );
  }

  Future<PickedPrescriptionFile?> _image(ImageSource source) async {
    final photo =
        await _imagePicker.pickImage(source: source, imageQuality: 85);
    if (photo == null) return null;
    return PickedPrescriptionFile(
      bytes: await photo.readAsBytes(),
      filename: photo.name,
      mimeType: prescriptionMimeFor(photo.name, reported: photo.mimeType),
    );
  }
}

/// "Upload and get a quote": the customer sends a prescription to a pharmacy
/// (or any nearby one) without a cart; the pharmacy answers with a quote.
class PrescriptionController extends GetxController {
  PrescriptionController({
    PrescriptionRepository? repository,
    PrescriptionFilePicker? picker,
  })  : _repository = repository ?? Get.find<PrescriptionRepository>(),
        _picker = picker ?? PrescriptionFilePicker();

  final PrescriptionRepository _repository;
  final PrescriptionFilePicker _picker;

  final pickedFiles = <PickedPrescriptionFile>[].obs;
  final isSubmitting = false.obs;
  final errorMessage = ''.obs;

  /// Null = any nearby pharmacy.
  final selectedPharmacy = Rxn<PharmacyOption>();
  final pharmacies = <PharmacyOption>[].obs;
  final notes = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Opened from a store page: send it to that pharmacy.
    final args = Get.arguments;
    if (args is PharmacyOption) selectedPharmacy.value = args;
    _loadPharmacies();
  }

  Future<void> _loadPharmacies() async {
    try {
      pharmacies.assignAll(await _repository.pharmacies());
    } catch (_) {
      // "Any nearby pharmacy" still works without the list.
    }
  }

  bool get canSubmit => pickedFiles.isNotEmpty && !isSubmitting.value;

  void selectPharmacy(PharmacyOption? pharmacy) =>
      selectedPharmacy.value = pharmacy;

  Future<void> pickFromCamera() => _add(_picker.camera());
  Future<void> pickFromGallery() => _add(_picker.gallery());
  Future<void> pickFile() => _add(_picker.file());

  Future<void> _add(Future<PickedPrescriptionFile?> pick) async {
    final file = await pick;
    if (file != null) pickedFiles.add(file);
  }

  void removeFile(int index) => pickedFiles.removeAt(index);

  Future<void> submit() async {
    if (!canSubmit) return;

    isSubmitting.value = true;
    errorMessage.value = '';
    try {
      final uploaded = <UploadedPrescriptionFile>[];
      for (final file in pickedFiles) {
        final path = await _repository.uploadFile(file.bytes, file.filename);
        uploaded.add((path: path, mimeType: file.mimeType));
      }

      final selectedPatient = Get.isRegistered<PatientController>()
          ? Get.find<PatientController>().selected.value
          : null;

      final prescription = await _repository.submit(
        kind: 'quote',
        patientId: selectedPatient?.id,
        pharmacyId: selectedPharmacy.value?.id,
        notes: notes.value,
        files: uploaded,
      );

      // Sent: clear the form and replace this screen, so Back can't lead
      // to a second submit of the same pages.
      pickedFiles.clear();
      notes.value = '';
      AppNav.offNamed(AppRoutes.prescriptionStatusWithId('${prescription.id}'));
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (e) {
      errorMessage.value = l10n.rxSubmitFailed;
    } finally {
      isSubmitting.value = false;
    }
  }
}
