import 'package:get/get.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/payments/models/payment_models.dart';
import '../../../core/payments/payment_repository.dart';
import '../../../core/payments/payment_service.dart';
import '../../../core/payments/widgets/payment_processing_sheet.dart';
import '../data/lab_test_repository.dart';
import '../models/lab_booking.dart';

/// "My lab bookings" (GET /api/lab-tests/bookings) — kept apart from
/// delivery orders: a lab visit has a slot, not a rider.
class LabBookingsController extends GetxController {
  LabBookingsController({LabTestRepository? repository})
      : _repository = repository ?? Get.find<LabTestRepository>();

  final LabTestRepository _repository;

  final bookings = <LabBooking>[].obs;
  final isLoading = true.obs;
  final isLoadingMore = false.obs;
  final loadError = ''.obs;

  int _page = 1;
  bool _hasMore = false;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    loadError.value = '';
    try {
      final result = await _repository.bookings();
      _page = 1;
      _hasMore = result.hasMore;
      bookings.assignAll(result.items);
    } on ApiException catch (e) {
      loadError.value = e.message;
    } catch (_) {
      loadError.value = l10n.labBookingsLoadError;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (!_hasMore || isLoadingMore.value) return;
    isLoadingMore.value = true;
    try {
      final result = await _repository.bookings(page: _page + 1);
      _page++;
      _hasMore = result.hasMore;
      bookings.addAll(result.items);
    } catch (_) {
    } finally {
      isLoadingMore.value = false;
    }
  }
}

/// One lab booking: pay if unpaid, cancel or move it while allowed.
class LabBookingDetailController extends GetxController {
  LabBookingDetailController({
    LabTestRepository? repository,
    PaymentRepository? paymentRepository,
    PaymentService? paymentService,
  })  : _repository = repository ?? Get.find<LabTestRepository>(),
        _paymentRepository = paymentRepository ?? Get.find<PaymentRepository>(),
        _paymentService = paymentService ?? Get.find<PaymentService>();

  final LabTestRepository _repository;
  final PaymentRepository _paymentRepository;
  final PaymentService _paymentService;

  final bookingId = int.tryParse(Get.parameters['id'] ?? '') ?? 0;

  final booking = Rxn<LabBooking>();
  final isLoading = true.obs;
  final isBusy = false.obs;
  final loadError = ''.obs;
  final gateways = <PaymentGatewayOption>[].obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    loadError.value = '';
    try {
      booking.value = await _repository.booking(bookingId);
      if (booking.value!.awaitingPayment && gateways.isEmpty) {
        try {
          gateways
              .assignAll((await _paymentRepository.fetchMethods()).gateways);
        } catch (_) {}
      }
    } on ApiException catch (e) {
      loadError.value = e.message;
    } catch (_) {
      loadError.value = l10n.labBookingsLoadError;
    } finally {
      isLoading.value = false;
    }
  }

  Future<LabAvailability?> availableSlots() async {
    final current = booking.value;
    if (current == null) return null;
    try {
      return await _repository.slots(
          labId: current.labId, bookingId: current.id);
    } catch (_) {
      return null;
    }
  }

  /// Each returns an error message, or null on success.
  Future<String?> cancel() => _run(() => _repository.cancel(bookingId));

  Future<String?> reschedule(LabSlot slot) =>
      _run(() => _repository.reschedule(bookingId, slot));

  Future<PaymentResult?> pay(PaymentGatewayOption option) async {
    if (isBusy.value) return null;
    isBusy.value = true;
    try {
      final result = await settleOrWaitForPayment(
        await _paymentService.payForOrder(orderId: bookingId, option: option),
      );
      await load();
      return result;
    } finally {
      isBusy.value = false;
    }
  }

  Future<String?> _run(Future<LabBooking> Function() action) async {
    if (isBusy.value) return null;
    isBusy.value = true;
    try {
      booking.value = await action();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return l10n.labBookFailed;
    } finally {
      isBusy.value = false;
    }
  }
}
