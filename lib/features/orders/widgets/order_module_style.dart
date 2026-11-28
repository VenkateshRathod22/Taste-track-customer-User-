import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/theme/module_palette.dart';

/// Per-vertical badge colour + icon for the orders list, drawn from the same
/// [ModulePalette] as the home tiles and module headers.
class OrderModuleStyle {
  const OrderModuleStyle({
    required this.tint,
    required this.icon,
    required this.storeNoun,
  });

  final ModuleTint tint;
  final IconData icon;

  Color get color => tint.accent;
  Color get soft => tint.soft;

  /// Used in waiting copy: "Waiting for the pharmacist to confirm".
  final String storeNoun;

  static const grocery = OrderModuleStyle(
    tint: ModulePalette.grocery,
    icon: PhosphorIconsFill.basket,
    storeNoun: 'store',
  );

  static const food = OrderModuleStyle(
    tint: ModulePalette.food,
    icon: PhosphorIconsFill.forkKnife,
    storeNoun: 'restaurant',
  );

  static const pharmacy = OrderModuleStyle(
    tint: ModulePalette.pharmacy,
    icon: PhosphorIconsFill.firstAidKit,
    storeNoun: 'pharmacist',
  );

  static const shops = OrderModuleStyle(
    tint: ModulePalette.shops,
    icon: PhosphorIconsFill.storefront,
    storeNoun: 'store',
  );

  static const parcel = OrderModuleStyle(
    tint: ModulePalette.parcel,
    icon: PhosphorIconsFill.package,
    storeNoun: 'courier',
  );

  static OrderModuleStyle of(String? module) {
    return switch (module) {
      'grocery' => grocery,
      'food' => food,
      'pharmacy' || 'lab_test' || 'consultation' => pharmacy,
      'parcel' => parcel,
      _ => shops,
    };
  }
}
