import 'package:flutter/material.dart';

/// Identity colours for one vertical: the saturated colour that fills its
/// module header, the pastel wash on its home tile, and the mid-tone accent
/// used for icons and badges.
class ModuleTint {
  const ModuleTint({
    required this.header,
    required this.accent,
    required this.soft,
  });

  /// Deep shade for large surfaces carrying white text — the module header.
  /// One step darker than [accent] so white subtitles clear 4.5:1; Food keeps
  /// the brand orange, which already carries white on every CTA.
  final Color header;

  /// Mid-tone for icons, badges and small emphasis on white.
  final Color accent;

  /// Pastel wash for tiles and soft fills.
  final Color soft;
}

/// One source for each module's colours so the home tile, the module header
/// and the orders list never drift apart.
abstract final class ModulePalette {
  static const food = ModuleTint(
    header: Color(0xFFE8590C),
    accent: Color(0xFFE8590C),
    soft: Color(0xFFFDEEE3),
  );

  static const grocery = ModuleTint(
    header: Color(0xFF15803D),
    accent: Color(0xFF16A34A),
    soft: Color(0xFFE7F6EC),
  );

  static const pharmacy = ModuleTint(
    header: Color(0xFF1D4ED8),
    accent: Color(0xFF2563EB),
    soft: Color(0xFFE9F0FB),
  );

  static const shops = ModuleTint(
    header: Color(0xFF6D28D9),
    accent: Color(0xFF7C3AED),
    soft: Color(0xFFF3EEFB),
  );

  static const parcel = ModuleTint(
    header: Color(0xFF0E7490),
    accent: Color(0xFF0891B2),
    soft: Color(0xFFE3F4F8),
  );
}
