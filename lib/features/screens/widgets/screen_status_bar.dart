import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rapidmart_screens/rapidmart_screens.dart' show ScreenTheme;

/// Status-bar styles for campaign skins (spec P2.4 / P2.11).
abstract final class ScreenStatusBar {
  /// The style a skinned header needs, or null when the skin leaves the
  /// header colours alone.
  static SystemUiOverlayStyle? forTheme(ScreenTheme? theme) {
    final icons = theme?.statusBarIconBrightness;
    if (icons == null) return null;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      // iOS reads the bar's *background* brightness instead.
      statusBarBrightness:
          icons == Brightness.light ? Brightness.dark : Brightness.light,
    );
  }

  /// The app's normal style (as main.dart sets it): dark icons in the light
  /// theme, light icons in the dark theme.
  static SystemUiOverlayStyle standard(Brightness themeBrightness) {
    final dark = themeBrightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
    );
  }
}
