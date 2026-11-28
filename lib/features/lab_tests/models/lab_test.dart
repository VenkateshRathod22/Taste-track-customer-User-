import '../../../core/i18n/l10n.dart';

class LabTest {
  const LabTest({
    required this.id,
    required this.name,
    this.description,
    required this.parameterCount,
    required this.fastingRequired,
    required this.fastingLabel,
    this.reportTurnaround,
    required this.price,
    this.compareAtPrice,
  });

  factory LabTest.fromJson(Map<String, dynamic> json) {
    return LabTest(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      parameterCount: json['parameter_count'] as int? ?? 1,
      fastingRequired: json['fasting_required'] as bool? ?? false,
      fastingLabel: json['fasting_label'] as String? ?? l10n.labNoFasting,
      reportTurnaround: json['report_turnaround'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      compareAtPrice: (json['compare_at_price'] as num?)?.toDouble(),
    );
  }

  final int id;
  final String name;
  final String? description;
  final int parameterCount;
  final bool fastingRequired;
  final String fastingLabel;
  final String? reportTurnaround;
  final double price;
  final double? compareAtPrice;

  String get parametersLabel => l10n.labParameters(parameterCount);
}
