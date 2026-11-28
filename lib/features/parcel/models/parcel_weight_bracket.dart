import '../../../core/i18n/l10n.dart';

enum ParcelWeightBracket {
  upTo1kg(apiLabel: '≤ 1 kg', weightKg: 1),
  oneTo5kg(apiLabel: '1–5 kg', weightKg: 5),
  fiveTo20kg(apiLabel: '5–20 kg', weightKg: 20),
  over20kg(apiLabel: '20+ kg', weightKg: null);

  const ParcelWeightBracket({required this.apiLabel, required this.weightKg});

  /// English wording folded into the request's `contents` text.
  final String apiLabel;

  /// Sent as `weight_kg` — the bracket's upper bound. Null for the open-ended
  /// bracket, where any single number would be made up.
  final double? weightKg;

  String label(AppLocalizations l10n) => switch (this) {
        upTo1kg => l10n.parcelWeightUpTo1,
        oneTo5kg => l10n.parcelWeight1To5,
        fiveTo20kg => l10n.parcelWeight5To20,
        over20kg => l10n.parcelWeightOver20,
      };
}
