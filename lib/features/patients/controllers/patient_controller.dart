import 'package:get/get.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../data/patient_repository.dart';
import '../models/patient.dart';

/// Cross-cutting "who is this for?" state, shared by the prescription-upload
/// flow and doctor-consultation booking — registered permanently in
/// AppBinding rather than scoped per-screen.
class PatientController extends GetxController {
  PatientController({PatientRepository? repository})
      : _repository = repository ?? Get.find<PatientRepository>();

  final PatientRepository _repository;

  final patients = <Patient>[].obs;
  final selected = Rxn<Patient>();
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      final loaded = await _repository.list();
      patients.assignAll(loaded);
      selected.value ??=
          loaded.firstWhereOrNull((p) => p.isSelf) ?? loaded.firstOrNull;
    } catch (_) {
      // Picker just shows "Myself" as a fallback if the list can't load.
    } finally {
      isLoading.value = false;
    }
  }

  void select(Patient patient) => selected.value = patient;

  /// Forget everything — for logout, so the next account starts clean.
  void clear() {
    patients.clear();
    selected.value = null;
  }

  /// Renames / re-relates a family member. Null on success, else the
  /// message to show.
  Future<String?> updateMember(Patient patient,
      {required String name, String? relation}) async {
    try {
      final updated =
          await _repository.update(patient.id, name: name, relation: relation);
      final i = patients.indexWhere((p) => p.id == patient.id);
      if (i >= 0) patients[i] = updated;
      if (selected.value?.id == patient.id) selected.value = updated;
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return l10n.patientSaveFailed;
    }
  }

  /// Removes a family member (never "Myself"). Null on success, else the
  /// message to show.
  Future<String?> removeMember(Patient patient) async {
    if (patient.isSelf) return null;
    try {
      await _repository.delete(patient.id);
      patients.removeWhere((p) => p.id == patient.id);
      if (selected.value?.id == patient.id) {
        selected.value =
            patients.firstWhereOrNull((p) => p.isSelf) ?? patients.firstOrNull;
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return l10n.patientSaveFailed;
    }
  }

  /// Adds a family member and selects them. Returns the new patient, or an
  /// error message (the server's when it gave one) on failure.
  Future<({Patient? patient, String? error})> addMember({
    required String name,
    String? relation,
  }) async {
    try {
      final created = await _repository.create(name: name, relation: relation);
      patients.add(created);
      selected.value = created;
      return (patient: created, error: null);
    } on ApiException catch (e) {
      return (patient: null, error: e.message);
    } catch (_) {
      return (patient: null, error: l10n.patientAddFailed);
    }
  }
}
