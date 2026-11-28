import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../data/doctor_repository.dart';
import '../models/doctor_profile.dart';

class DoctorListController extends GetxController {
  DoctorListController({DoctorRepository? repository})
      : _repository = repository ?? Get.find<DoctorRepository>();

  final DoctorRepository _repository;

  /// Specialty keys the backend filters on. Labels live in l10n — see
  /// [specialtyLabel].
  static const specialties = [
    'general',
    'skin_hair',
    'child',
    'womens',
    'mental',
    'dental',
  ];

  static String specialtyLabel(AppLocalizations l10n, String key) =>
      switch (key) {
        'general' => l10n.doctorSpecialtyGeneral,
        'skin_hair' => l10n.doctorSpecialtySkinHair,
        'child' => l10n.doctorSpecialtyChild,
        'womens' => l10n.doctorSpecialtyWomens,
        'mental' => l10n.doctorSpecialtyMental,
        'dental' => l10n.doctorSpecialtyDental,
        _ => key,
      };

  final selectedSpecialty = 'general'.obs;

  /// Name / specialty search (GET /api/doctors?search=), debounced.
  final searchQuery = ''.obs;
  final searchController = TextEditingController();
  Worker? _searchWorker;
  final onlineNowOnly = false.obs;
  final doctors = <DoctorProfile>[].obs;
  final isLoading = true.obs;

  /// Why the last load failed — shown with Retry instead of "no doctors".
  final loadError = ''.obs;

  int _loadSeq = 0;

  @override
  void onInit() {
    super.onInit();
    ever(selectedSpecialty, (_) => load());
    ever(onlineNowOnly, (_) => load());
    _searchWorker = debounce(searchQuery, (_) => load(),
        time: const Duration(milliseconds: 350));
    load();
  }

  @override
  void onClose() {
    _searchWorker?.dispose();
    searchController.dispose();
    super.onClose();
  }

  void setSearch(String query) => searchQuery.value = query;

  Future<void> load() async {
    final seq = ++_loadSeq;
    isLoading.value = true;
    loadError.value = '';
    try {
      final results = await _repository.list(
        // A search looks across every specialty.
        specialty:
            searchQuery.value.trim().isEmpty ? selectedSpecialty.value : 'all',
        onlineNow: onlineNowOnly.value ? true : null,
        search: searchQuery.value.trim(),
      );
      if (seq != _loadSeq) return;
      doctors.assignAll(results);
    } on ApiException catch (e) {
      if (seq != _loadSeq) return;
      doctors.clear();
      loadError.value = e.message;
    } catch (_) {
      if (seq != _loadSeq) return;
      doctors.clear();
      loadError.value = l10n.doctorLoadError;
    } finally {
      if (seq == _loadSeq) isLoading.value = false;
    }
  }

  void selectSpecialty(String specialty) => selectedSpecialty.value = specialty;
}
