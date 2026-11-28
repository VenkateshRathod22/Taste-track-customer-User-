import 'package:get/get.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../data/consultation_repository.dart';
import '../models/consultation.dart';

/// "My consultations" (GET /api/consultations): history, doctor notes, and
/// unpaid bookings to pay or cancel — also after an app restart.
class MyConsultationsController extends GetxController {
  MyConsultationsController({ConsultationRepository? repository})
      : _repository = repository ?? Get.find<ConsultationRepository>();

  final ConsultationRepository _repository;

  final consultations = <Consultation>[].obs;
  final isLoading = true.obs;
  final isLoadingMore = false.obs;
  final loadError = ''.obs;
  final busyId = RxnInt();

  int _page = 1;
  bool _hasMore = false;

  bool get hasMore => _hasMore;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    loadError.value = '';
    try {
      final result = await _repository.list(page: 1);
      _page = 1;
      _hasMore = result.hasMore;
      consultations.assignAll(result.items);
    } on ApiException catch (e) {
      loadError.value = e.message;
    } catch (_) {
      loadError.value = l10n.consultListLoadError;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (!_hasMore || isLoadingMore.value) return;
    isLoadingMore.value = true;
    try {
      final result = await _repository.list(page: _page + 1);
      _page++;
      _hasMore = result.hasMore;
      consultations.addAll(result.items);
    } catch (_) {
      // Scrolling again retries.
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Opens the paid consultation's chat; returns its id.
  Future<int?> openChat(Consultation consultation) async {
    busyId.value = consultation.id;
    try {
      return await _repository.openChat(consultation.id);
    } catch (_) {
      return null;
    } finally {
      busyId.value = null;
    }
  }

  /// Returns an error message, or null when cancelled.
  Future<String?> cancel(Consultation consultation) async {
    busyId.value = consultation.id;
    try {
      final updated = await _repository.cancel(consultation.id);
      final index = consultations.indexWhere((c) => c.id == updated.id);
      if (index >= 0) consultations[index] = updated;
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return l10n.consultBookingFailed;
    } finally {
      busyId.value = null;
    }
  }
}
