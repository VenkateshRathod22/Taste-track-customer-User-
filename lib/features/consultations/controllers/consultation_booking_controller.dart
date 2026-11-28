import 'package:get/get.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/payments/models/payment_models.dart';
import '../../../core/payments/payment_repository.dart';
import '../../../core/payments/payment_service.dart';
import '../../../core/payments/widgets/payment_processing_sheet.dart';
import '../../patients/controllers/patient_controller.dart';
import '../data/consultation_repository.dart';
import '../models/consultation.dart';
import '../models/doctor_profile.dart';

/// The outcome of "Consult · fee".
class ConsultationPayOutcome {
  const ConsultationPayOutcome(
      {this.chatId, this.errorMessage, this.processing = false});

  final int? chatId;
  final String? errorMessage;

  /// The provider is still settling the payment — not a failure, no retry.
  final bool processing;
}

class ConsultationBookingController extends GetxController {
  ConsultationBookingController({
    required this.doctor,
    ConsultationRepository? repository,
    PaymentRepository? paymentRepository,
    PaymentService? paymentService,
  })  : _repository = repository ?? Get.find<ConsultationRepository>(),
        _paymentRepository = paymentRepository ?? Get.find<PaymentRepository>(),
        _paymentService = paymentService ?? Get.find<PaymentService>();

  final DoctorProfile doctor;
  final ConsultationRepository _repository;
  final PaymentRepository _paymentRepository;
  final PaymentService _paymentService;

  final gateways = <PaymentGatewayOption>[].obs;
  final selectedGateway = Rxn<PaymentGatewayOption>();
  final isLoadingMethods = true.obs;
  final isBooking = false.obs;

  /// Unpaid bookings with this doctor, from the server (survives restarts
  /// and logouts — nothing is cached in the app).
  final unpaid = <Consultation>[].obs;

  /// Couldn't load the payment methods — shown with Retry.
  final methodsError = ''.obs;

  PatientController get patients => Get.find<PatientController>();

  /// An unpaid booking for this doctor and the selected patient is waiting,
  /// so the button reads "Retry payment". Reactive (reads Rx values).
  bool get hasUnpaidBooking {
    final patientId = patients.selected.value?.id;
    return unpaid.any((c) => c.patient?.id == patientId);
  }

  Future<void> loadPaymentMethods() async {
    isLoadingMethods.value = true;
    methodsError.value = '';
    try {
      final methods = await _paymentRepository.fetchMethods();
      gateways.assignAll(methods.gateways);
      selectedGateway.value ??= methods.gateways.firstOrNull;
    } on ApiException catch (e) {
      methodsError.value = e.message;
    } catch (_) {
      methodsError.value = l10n.consultMethodsError;
    } finally {
      isLoadingMethods.value = false;
    }

    try {
      final pending = await _repository.list(status: 'pending_payment');
      unpaid.assignAll(pending.items.where((c) => c.doctor?.id == doctor.id));
    } catch (_) {
      // Booking still resumes the unpaid one server-side.
    }
  }

  void selectGateway(PaymentGatewayOption option) =>
      selectedGateway.value = option;

  /// Books the consultation (the server resumes an unpaid one), pays the
  /// fee, and returns the chat id once payment settles.
  Future<ConsultationPayOutcome> bookAndPay() async {
    final option = selectedGateway.value;
    if (option == null || isBooking.value) {
      return const ConsultationPayOutcome();
    }

    isBooking.value = true;
    try {
      final Consultation consultation;
      try {
        consultation = await _repository.book(
          doctorProfileId: doctor.id,
          patientId: patients.selected.value?.id,
        );
      } on ApiException catch (e) {
        return ConsultationPayOutcome(errorMessage: e.message);
      }
      if (!unpaid.any((c) => c.id == consultation.id)) unpaid.add(consultation);

      final result = await settleOrWaitForPayment(
        await _paymentService.payForConsultation(
          consultationId: consultation.id,
          option: option,
        ),
      );

      if (result.isUnsettled) {
        return const ConsultationPayOutcome(processing: true);
      }

      if (result.cancelled) {
        return ConsultationPayOutcome(errorMessage: l10n.consultUnpaidSaved);
      }

      if (!result.succeeded) {
        final reason = result.message ?? l10n.paymentNotCompleted;
        return ConsultationPayOutcome(
            errorMessage: '$reason ${l10n.consultUnpaidSaved}');
      }

      unpaid.removeWhere((c) => c.id == consultation.id);
      final chatId = await _repository.openChat(consultation.id);
      return ConsultationPayOutcome(chatId: chatId);
    } catch (e) {
      return ConsultationPayOutcome(errorMessage: l10n.consultBookingFailed);
    } finally {
      isBooking.value = false;
    }
  }
}
