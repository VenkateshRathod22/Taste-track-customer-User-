import '../../patients/models/patient.dart';
import 'doctor_profile.dart';

class Consultation {
  const Consultation({
    required this.id,
    required this.status,
    required this.statusLabel,
    required this.fee,
    required this.mode,
    this.currency,
    this.orderNumber,
    this.awaitingPayment = false,
    this.canChat = false,
    this.doctor,
    this.patient,
    this.doctorNotes,
    this.paidAt,
    this.endedAt,
    this.createdAt,
  });

  factory Consultation.fromJson(Map<String, dynamic> json) {
    final doctorJson = json['doctor'];
    final patientJson = json['patient'];
    final status = json['status'] as String? ?? 'pending_payment';

    return Consultation(
      id: json['id'] as int,
      status: status,
      statusLabel: json['status_label'] as String? ?? '',
      fee: (json['fee'] as num?)?.toDouble() ?? 0,
      mode: json['mode'] as String? ?? 'chat',
      currency: json['currency'] as String?,
      orderNumber: json['order_number'] as String?,
      awaitingPayment:
          json['awaiting_payment'] as bool? ?? status == 'pending_payment',
      canChat: json['can_chat'] as bool? ?? false,
      doctor: doctorJson is Map
          ? DoctorProfile.fromJson(Map<String, dynamic>.from(doctorJson))
          : null,
      patient: patientJson is Map
          ? Patient.fromJson(Map<String, dynamic>.from(patientJson))
          : null,
      doctorNotes: json['doctor_notes'] as String?,
      paidAt: DateTime.tryParse(json['paid_at'] as String? ?? '')?.toLocal(),
      endedAt: DateTime.tryParse(json['ended_at'] as String? ?? '')?.toLocal(),
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '')?.toLocal(),
    );
  }

  final int id;

  /// pending_payment | paid | in_progress | completed | cancelled
  final String status;
  final String statusLabel;
  final double fee;
  final String mode;

  /// The clinic's currency (null from older servers: use the market's).
  final String? currency;
  final String? orderNumber;
  final bool awaitingPayment;
  final bool canChat;
  final DoctorProfile? doctor;
  final Patient? patient;

  /// The doctor's summary, shared once the consultation is completed.
  final String? doctorNotes;
  final DateTime? paidAt;
  final DateTime? endedAt;
  final DateTime? createdAt;
}
