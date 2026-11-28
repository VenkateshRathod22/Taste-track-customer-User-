import '../../../core/i18n/l10n.dart';
import 'lab_test.dart';

class LabTestPackage {
  const LabTestPackage({
    required this.id,
    required this.name,
    this.description,
    this.badgeLabel,
    required this.fastingRequired,
    required this.fastingLabel,
    this.reportTurnaround,
    required this.price,
    this.compareAtPrice,
    this.tests = const [],
    int? testCount,
    this.testsTotal,
    this.savings,
  }) : testCount = testCount ?? tests.length;

  factory LabTestPackage.fromJson(Map<String, dynamic> json) {
    final testsJson = json['tests'] as List? ?? const [];

    return LabTestPackage(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      badgeLabel: json['badge_label'] as String?,
      fastingRequired: json['fasting_required'] as bool? ?? false,
      fastingLabel: json['fasting_label'] as String? ?? l10n.labNoFasting,
      reportTurnaround: json['report_turnaround'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      compareAtPrice: (json['compare_at_price'] as num?)?.toDouble(),
      tests: testsJson
          .map((item) =>
              LabTest.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      testCount: (json['test_count'] as num?)?.toInt(),
      testsTotal: (json['tests_total'] as num?)?.toDouble(),
      savings: (json['savings'] as num?)?.toDouble(),
    );
  }

  final int id;
  final String name;
  final String? description;
  final String? badgeLabel;
  final bool fastingRequired;
  final String fastingLabel;
  final String? reportTurnaround;
  final double price;
  final double? compareAtPrice;
  final List<LabTest> tests;

  /// How many tests the package includes (`test_count`).
  final int testCount;

  /// The included tests bought one by one (`tests_total`).
  final double? testsTotal;

  /// What the package saves over [testsTotal] (`savings`); shown when > 0.
  final double? savings;

  bool includes(int testId) => tests.any((t) => t.id == testId);
}
