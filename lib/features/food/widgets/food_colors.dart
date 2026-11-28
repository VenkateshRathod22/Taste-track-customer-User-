import 'package:flutter/material.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

/// Food-module colour roles, mapped onto [RapidColors] so they follow the
/// app's light/dark brightness instead of fixed light-mode hexes.
abstract final class FoodColors {
  static Color get ink => RapidColors.ink;
  static Color get muted => RapidColors.inkMuted;
  static Color get border => RapidColors.border;
  static Color get field => RapidColors.surface2;
  static Color get surface => RapidColors.surface;
  static Color get primarySoft => RapidColors.accentSoft;
  static Color get success => RapidColors.success;
  static Color get danger => RapidColors.danger;

  /// Rating star — the same amber in both themes.
  static const star = Color(0xFFF59E0B);

  static Color get primary => RapidColors.primary;
}
