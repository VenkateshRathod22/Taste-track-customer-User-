import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_bootstrap.dart';
import '../config/app_config_controller.dart';

/// The operator's uploaded logo from bootstrap branding, or [fallback] (the
/// built-in wordmark) when none is uploaded, it is an SVG (this app has no
/// SVG renderer), or it fails to load.
///
/// On a dark theme or when [onDark] is set, the dark-background logo is used
/// (falling back to the regular one).
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    required this.height,
    required this.fallback,
    this.onDark = false,
    this.padding,
    this.alignment = Alignment.center,
    this.branding,
  });

  final double height;

  /// Rendered untouched whenever there is no usable logo.
  final Widget fallback;

  /// The logo sits on a dark/saturated surface regardless of the theme.
  final bool onDark;

  /// Space around the logo, applied only when a logo is drawn so the
  /// [fallback] keeps its exact layout.
  final EdgeInsetsGeometry? padding;

  /// Where the logo sits inside the space it's given (e.g. start-aligned in
  /// a full-width list row).
  final AlignmentGeometry alignment;

  /// Overrides the live branding (tests).
  final AppBranding? branding;

  /// False for missing URLs and SVGs, which `Image.network` can't decode.
  static bool isSupportedUrl(String? url) {
    if (url == null || url.isEmpty) return false;
    final path = Uri.tryParse(url)?.path ?? url;
    return !path.toLowerCase().endsWith('.svg');
  }

  /// The logo URL to draw for [branding], or null to show the fallback.
  static String? resolveUrl(AppBranding branding, {required bool onDark}) {
    final url = branding.logoFor(onDark: onDark);
    return isSupportedUrl(url) ? url : null;
  }

  @override
  Widget build(BuildContext context) {
    final override = branding;
    if (override != null) return _build(context, override);
    if (!Get.isRegistered<AppConfigController>()) {
      return _build(context, const AppBranding());
    }
    final config = Get.find<AppConfigController>();
    return Obx(() => _build(context, config.branding));
  }

  Widget _build(BuildContext context, AppBranding brand) {
    final dark = onDark || Theme.of(context).brightness == Brightness.dark;
    final url = resolveUrl(brand, onDark: dark);
    if (url == null) return fallback;
    final pad = padding;
    Widget padded(Widget child) =>
        pad == null ? child : Padding(padding: pad, child: child);
    return Image.network(
      url,
      key: ValueKey(url),
      height: height,
      fit: BoxFit.contain,
      alignment: alignment,
      semanticLabel: brand.siteTitle,
      // Hold the logo's height while it downloads so nothing jumps.
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
          padded(wasSynchronouslyLoaded || frame != null
              ? child
              : SizedBox(height: height)),
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}
