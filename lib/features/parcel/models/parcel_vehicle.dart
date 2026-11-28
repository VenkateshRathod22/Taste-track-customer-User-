import 'package:flutter/widgets.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/i18n/l10n.dart';

enum ParcelVehicle {
  bike(maxKg: 5, icon: PhosphorIconsFill.motorcycle),
  car(maxKg: 20, icon: PhosphorIconsFill.carSimple),
  van(maxKg: 100, icon: PhosphorIconsFill.truck);

  const ParcelVehicle({required this.maxKg, required this.icon});

  /// Heaviest package this vehicle takes.
  final int maxKg;
  final IconData icon;

  String label(AppLocalizations l10n) => switch (this) {
        bike => l10n.parcelVehicleBike,
        car => l10n.parcelVehicleCar,
        van => l10n.parcelVehicleVan,
      };

  String weightLimit(AppLocalizations l10n) => l10n.parcelUpToKg(maxKg);
}
