import '../../../core/i18n/l10n.dart';
import '../../../core/money/money.dart';
import '../../../core/network/api_media.dart';

class DoctorProfile {
  const DoctorProfile({
    required this.id,
    required this.displayName,
    this.avatarUrl,
    required this.specialty,
    required this.specialtyLabel,
    this.qualification,
    required this.yearsExperience,
    this.languages = const [],
    required this.consultationFee,
    required this.rating,
    required this.reviewCount,
    required this.isOnline,
    required this.nextAvailableLabel,
    required this.isBookable,
    this.pharmacyName,
  });

  factory DoctorProfile.fromJson(Map<String, dynamic> json) {
    final pharmacy = json['pharmacy'] as Map?;

    return DoctorProfile(
      id: json['id'] as int,
      displayName: json['display_name'] as String? ?? '',
      avatarUrl: resolveMediaUrl(json['avatar_url'] as String?),
      specialty: json['specialty'] as String? ?? 'general',
      specialtyLabel:
          json['specialty_label'] as String? ?? l10n.doctorSpecialtyGeneral,
      qualification: json['qualification'] as String?,
      yearsExperience: json['years_experience'] as int? ?? 0,
      languages: (json['languages'] as List? ?? const [])
          .map((e) => e.toString())
          .toList(),
      consultationFee: (json['consultation_fee'] as num?)?.toDouble() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: json['review_count'] as int? ?? 0,
      isOnline: json['is_online'] as bool? ?? false,
      nextAvailableLabel:
          json['next_available_label'] as String? ?? l10n.doctorUnavailable,
      isBookable: json['is_bookable'] as bool? ?? false,
      pharmacyName: pharmacy?['store_name'] as String?,
    );
  }

  final int id;
  final String displayName;
  final String? avatarUrl;
  final String specialty;
  final String specialtyLabel;
  final String? qualification;
  final int yearsExperience;
  final List<String> languages;
  final double consultationFee;
  final double rating;
  final int reviewCount;
  final bool isOnline;
  final String nextAvailableLabel;
  final bool isBookable;
  final String? pharmacyName;

  String get feeLabel => Money.format(consultationFee);
  String get languagesLabel => languages.join(' · ');
}
