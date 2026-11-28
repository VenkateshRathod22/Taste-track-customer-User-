import 'package:flutter/material.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

/// This app's own brand definition — the one place to change Taste Tracke
/// Customer's colors/fonts without touching `packages/rapidmart_ui`.
///
/// Values below are Taste Tracke's current defaults, spelled out explicitly
/// (rather than just relying on `RapidBrand`'s own defaults) so this file is
/// the obvious place a white-label deployment edits.
abstract final class RapidMartBrand {
  static const light = RapidBrandColors(
    primary: Color(0xFFE8590C),
    accent: Color(0xFFE8590C),
    accentSoft: Color(0xFFFDF0E8),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFF2F4F7),
    ink: Color(0xFF0E1B15),
    success: Color(0xFF16A34A),
    warning: Color(0xFFF59E0B),
    danger: Color(0xFFEF4444),
    inkMuted: Color(0xFF667085),
    border: Color(0xFFE4E7EC),
    onAccent: Color(0xFFFFFFFF),
    onPrimary: Color(0xFFFFFFFF),
    accentStrong: Color(0xFFE8590C),
    successSoft: Color(0xFFDCFCE7),
    warningSoft: Color(0xFFFEF3C7),
    dangerSoft: Color(0xFFFEE2E2),
    aiBorder: Color(0xFFF5CDB0),
    shadowColor: Color(0xFFE8590C),
  );

  static const dark = RapidBrandColors(
    primary: Color(0xFFFF7A33),
    accent: Color(0xFFFF7A33),
    accentSoft: Color(0xFF33220F),
    surface: Color(0xFF171A1F),
    surface2: Color(0xFF0D0F12),
    ink: Color(0xFFF0F2F5),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    danger: Color(0xFFF87171),
    inkMuted: Color(0xFF98A2B3),
    border: Color(0xFF2A2F37),
    onAccent: Color(0xFF171A1F),
    onPrimary: Color(0xFF171A1F),
    accentStrong: Color(0xFFFF9D5C),
    successSoft: Color(0xFF163524),
    warningSoft: Color(0xFF33280F),
    dangerSoft: Color(0xFF3A1C1C),
    aiBorder: Color(0xFF5C3A22),
    shadowColor: Color(0xFF000000),
  );

  static const fonts = RapidBrandFonts(display: 'Sora', body: 'Manrope');

  static void apply() {
    RapidBrand.configure(light: light, dark: dark, fonts: fonts);
  }

  /// The brand colour the palettes were last built from (normalised hex).
  static String? _appliedPrimary;

  /// Applies the operator's brand colour (bootstrap `branding.primary_color`)
  /// as primary/accent in both palettes. Safe by construction: a missing or
  /// malformed value keeps the compiled-in palette, text on the colour picks
  /// white or ink by contrast, and the hand-tuned defaults stay untouched
  /// when the colour is Taste Tracke's own. Returns whether anything changed
  /// (the caller then rebuilds the app).
  static bool applyPrimary(String? hex) {
    final color = parseHex(hex);
    final key = color == null ? null : _hex(color);
    if (key == _appliedPrimary) return false;
    _appliedPrimary = key;
    if (color == null || color.toARGB32() == light.primary.toARGB32()) {
      RapidBrand.configure(light: light, dark: dark);
    } else {
      RapidBrand.configure(light: lightFor(color), dark: darkFor(color));
    }
    return true;
  }

  /// `#RRGGBB`, `RRGGBB`, `#RGB` or `#AARRGGBB` → an opaque colour; null for
  /// anything else.
  static Color? parseHex(String? hex) {
    var value = (hex ?? '').trim();
    if (value.startsWith('#')) value = value.substring(1);
    if (value.length == 3) {
      value = value.split('').map((c) => '$c$c').join();
    }
    if (value.length == 8) value = value.substring(2);
    if (value.length != 6 || !RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(value)) {
      return null;
    }
    return Color(0xFF000000 | int.parse(value, radix: 16));
  }

  static String _hex(Color c) =>
      c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2);

  /// Readable text on [background]: white on dark colours, [dark] otherwise.
  static Color onColor(Color background, {required Color dark}) =>
      background.computeLuminance() > 0.45 ? dark : const Color(0xFFFFFFFF);

  static RapidBrandColors lightFor(Color primary) {
    const white = Color(0xFFFFFFFF);
    final on = onColor(primary, dark: light.ink);
    return _with(
      light,
      primary: primary,
      accent: primary,
      accentStrong: primary,
      accentSoft: Color.lerp(white, primary, 0.10)!,
      aiBorder: Color.lerp(white, primary, 0.32)!,
      shadowColor: primary,
      onPrimary: on,
      onAccent: on,
    );
  }

  static RapidBrandColors darkFor(Color primary) {
    // Lift the colour a little so it holds up on the dark surface.
    final hsl = HSLColor.fromColor(primary);
    final lifted =
        hsl.withLightness((hsl.lightness + 0.08).clamp(0.45, 0.72)).toColor();
    final strong =
        hsl.withLightness((hsl.lightness + 0.16).clamp(0.55, 0.80)).toColor();
    final on = onColor(lifted, dark: dark.surface);
    return _with(
      dark,
      primary: lifted,
      accent: lifted,
      accentStrong: strong,
      accentSoft: Color.lerp(dark.surface, lifted, 0.18)!,
      aiBorder: Color.lerp(dark.surface, lifted, 0.35)!,
      shadowColor: dark.shadowColor,
      onPrimary: on,
      onAccent: on,
    );
  }

  static RapidBrandColors _with(
    RapidBrandColors base, {
    required Color primary,
    required Color accent,
    required Color accentStrong,
    required Color accentSoft,
    required Color aiBorder,
    required Color shadowColor,
    required Color onPrimary,
    required Color onAccent,
  }) =>
      RapidBrandColors(
        primary: primary,
        accent: accent,
        accentSoft: accentSoft,
        surface: base.surface,
        surface2: base.surface2,
        ink: base.ink,
        success: base.success,
        warning: base.warning,
        danger: base.danger,
        inkMuted: base.inkMuted,
        border: base.border,
        onAccent: onAccent,
        onPrimary: onPrimary,
        accentStrong: accentStrong,
        successSoft: base.successSoft,
        warningSoft: base.warningSoft,
        dangerSoft: base.dangerSoft,
        aiBorder: aiBorder,
        shadowColor: shadowColor,
      );
}
