import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import 'home_no_coverage_state.dart';

enum HomeCatalogEmptyKind {
  /// No delivery location chosen yet.
  noLocation,

  /// Address is set but outside any delivery zone.
  outsideZone,

  /// Zone resolved, but no shops serve it.
  noStores,
}

/// The operator's app name from bootstrap branding (white-label safe).
String homeBrandName() => Get.isRegistered<AppConfigController>()
    ? Get.find<AppConfigController>().branding.siteTitle
    : '';

class HomeCatalogEmptyState extends StatelessWidget {
  const HomeCatalogEmptyState({
    super.key,
    required this.kind,
    required this.onChangeLocation,
    this.locationLabel = '',
  });

  final HomeCatalogEmptyKind kind;
  final VoidCallback onChangeLocation;

  /// Resolved address label, used by the outside-zone hero copy.
  final String locationLabel;

  IconData get _icon => switch (kind) {
        HomeCatalogEmptyKind.noLocation => PhosphorIconsRegular.mapPinLine,
        HomeCatalogEmptyKind.outsideZone => PhosphorIconsRegular.mapTrifold,
        HomeCatalogEmptyKind.noStores => PhosphorIconsRegular.storefront,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (kind == HomeCatalogEmptyKind.outsideZone) {
      return HomeNoCoverageState(
        locationLabel:
            locationLabel.trim().isEmpty ? l10n.homeThisAddress : locationLabel,
        onChangeLocation: onChangeLocation,
      );
    }

    final title = switch (kind) {
      HomeCatalogEmptyKind.noLocation => l10n.homeEmptyNoLocationTitle,
      HomeCatalogEmptyKind.outsideZone => l10n.homeNoCoverageTitle,
      HomeCatalogEmptyKind.noStores => l10n.homeEmptyNoStoresTitle,
    };
    final body = switch (kind) {
      HomeCatalogEmptyKind.noLocation => l10n.homeEmptyNoLocationBody,
      HomeCatalogEmptyKind.outsideZone => l10n.homeEmptyNoStoresBody,
      HomeCatalogEmptyKind.noStores => l10n.homeEmptyNoStoresBody,
    };
    final cta = switch (kind) {
      HomeCatalogEmptyKind.noLocation => l10n.homeEmptyChooseLocation,
      HomeCatalogEmptyKind.outsideZone => l10n.homeChangeLocation,
      HomeCatalogEmptyKind.noStores => l10n.homeChangeLocation,
    };

    return _HomeMessageCard(
      icon: _icon,
      title: title,
      body: body,
      action: RapidButton(
        label: cta,
        variant: RapidButtonVariant.primary,
        expand: false,
        icon: const PhosphorIcon(PhosphorIconsRegular.mapPin, size: 16),
        onPressed: onChangeLocation,
      ),
    );
  }
}

class _HomeMessageCard extends StatelessWidget {
  const _HomeMessageCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
        decoration: BoxDecoration(
          color: RapidColors.surface2,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: RapidColors.accentSoft,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: PhosphorIcon(
                  icon,
                  size: 32,
                  color: RapidColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: RapidTextStyles.heading.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              body,
              textAlign: TextAlign.center,
              style: RapidTextStyles.body.copyWith(
                fontSize: 14.5,
                height: 1.45,
                color: RapidColors.inkMuted,
              ),
            ),
            const SizedBox(height: 24),
            action,
          ],
        ),
      ),
    );
  }
}
