import 'package:get/get.dart';

import '../../../core/orders/prescription_cover.dart';
import '../data/prescription_repository.dart';
import '../models/prescription.dart';
import 'prescription_controller.dart';

/// The checkout's prescription step (docs/PRESCRIPTIONS.md): the customer
/// picks prescriptions they already uploaded (still valid — the patient is
/// shown, nothing is chosen for them) and/or adds photos now. Photos are
/// uploaded only when the order is placed, and sent as stable paths, so an
/// abandoned checkout leaves nothing behind.
class CheckoutRxSelection {
  CheckoutRxSelection({
    PrescriptionRepository? repository,
    PrescriptionFilePicker? picker,
  })  : _repositoryOverride = repository,
        _picker = picker ?? PrescriptionFilePicker();

  final PrescriptionRepository? _repositoryOverride;
  final PrescriptionFilePicker _picker;

  PrescriptionRepository get _repository =>
      _repositoryOverride ?? Get.find<PrescriptionRepository>();

  final usable = <Prescription>[].obs;
  final pickedIds = <int>[].obs;
  final photos = <PickedPrescriptionFile>[].obs;
  final isLoading = false.obs;
  final loadFailed = false.obs;

  /// Paths of photos already uploaded by an earlier, failed placement.
  final Map<PickedPrescriptionFile, String> _uploaded = {};

  bool get isCovered => pickedIds.isNotEmpty || photos.isNotEmpty;

  /// The server's limits on one order (`prescription_ids` max 5, files max
  /// 6): the picker stops there instead of a generic 422 at placement.
  static const maxPrescriptions = 5;
  static const maxFiles = 6;

  bool get canPickMore => pickedIds.length < maxPrescriptions;
  bool get canAddFile => photos.length < maxFiles;

  Future<void> load() async {
    isLoading.value = true;
    loadFailed.value = false;
    try {
      usable.assignAll(await _repository.listUsable());
      pickedIds.removeWhere((id) => !usable.any((p) => p.id == id));
    } catch (_) {
      loadFailed.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  /// Picks or unpicks; returns false when picking would pass the limit.
  bool toggle(int prescriptionId) {
    if (pickedIds.remove(prescriptionId)) return true;
    if (!canPickMore) return false;
    pickedIds.add(prescriptionId);
    return true;
  }

  Future<void> addFromCamera() => _add(_picker.camera());
  Future<void> addFromGallery() => _add(_picker.gallery());
  Future<void> addFile() => _add(_picker.file());

  Future<void> _add(Future<PickedPrescriptionFile?> pick) async {
    if (!canAddFile) return;
    final file = await pick;
    if (file != null && canAddFile) photos.add(file);
  }

  void removePhoto(int index) => _uploaded.remove(photos.removeAt(index));

  /// What to send with the order; uploads new photos first. Throws if an
  /// upload fails (the order is then not placed).
  Future<PrescriptionCover?> buildCover({int? patientId}) async {
    if (!isCovered) return null;
    final files = <({String path, String? mimeType})>[];
    for (final photo in photos) {
      final path = _uploaded[photo] ??=
          await _repository.uploadFile(photo.bytes, photo.filename);
      files.add((path: path, mimeType: photo.mimeType));
    }
    return PrescriptionCover(
      prescriptionIds: pickedIds.toList(),
      files: files,
      patientId: patientId,
    );
  }

  /// After a placed order: start fresh next time.
  void reset() {
    pickedIds.clear();
    photos.clear();
    _uploaded.clear();
  }
}
