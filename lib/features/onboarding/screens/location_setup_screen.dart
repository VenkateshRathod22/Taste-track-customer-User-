import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/navigation/app_nav.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/location/models/place_models.dart';
import '../../../core/i18n/address_label.dart';
import '../../../core/i18n/l10n.dart';
import '../controllers/location_setup_controller.dart';

/// Set location — the first screen after onboarding, and "add an address"
/// from the picker. The city's map fills the screen with the delivery zones
/// shaded; the pin stays put while the map moves under it. The sheet says
/// what's under the pin and whether we deliver there, and only then offers
/// Confirm. Search opens full screen.
class LocationSetupScreen extends StatefulWidget {
  const LocationSetupScreen({super.key});

  @override
  State<LocationSetupScreen> createState() => _LocationSetupScreenState();
}

class _LocationSetupScreenState extends State<LocationSetupScreen> {
  LocationSetupController get controller => Get.find<LocationSetupController>();

  /// Measured each layout: the map is padded by it so its centre — and the
  /// fixed pin — sit in the part of the map the sheet doesn't cover.
  double _sheetHeight = 300;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final screen = MediaQuery.sizeOf(context);
    // Matches the map padding below.
    controller.mapViewport =
        Size(screen.width, screen.height - (top + 56) - (_sheetHeight - 16));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: RapidColors.surface,
        resizeToAvoidBottomInset: false,
        // Expand: every child is positioned except the (usually empty)
        // search panel slot, which would otherwise size the stack to 0×0.
        body: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: Obx(() => GoogleMap(
                    initialCameraPosition: controller.initialCamera,
                    onMapCreated: controller.onMapCreated,
                    onCameraMove: controller.onCameraMove,
                    onCameraIdle: controller.onCameraIdle,
                    polygons: controller.zonePolygons(RapidColors.primary),
                    padding: EdgeInsets.only(
                        top: top + 56, bottom: _sheetHeight - 16),
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    compassEnabled: false,
                    mapToolbarEnabled: false,
                    rotateGesturesEnabled: false,
                    tiltGesturesEnabled: false,
                  )),
            ),
            // Fixed pin, centred in the uncovered part of the map.
            Positioned(
              left: 0,
              right: 0,
              top: top + 56,
              bottom: _sheetHeight - 16,
              child: IgnorePointer(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 40),
                    child: Obx(() => PhosphorIcon(
                          PhosphorIconsFill.mapPin,
                          size: 44,
                          color: controller.pinOutside.value == true
                              ? RapidColors.inkMuted
                              : RapidColors.primary,
                        )),
                  ),
                ),
              ),
            ),
            // Search bar (opens the full-screen search) and back.
            Positioned(
              left: 16,
              right: 16,
              top: top + 8,
              child: Row(
                children: [
                  if (controller.fromPicker) ...[
                    _RoundButton(
                      icon: context.backArrow,
                      label: context.l10n.commonBack,
                      onTap: AppNav.back,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(child: _SearchTrigger(onTap: controller.openSearch)),
                ],
              ),
            ),
            PositionedDirectional(
              end: 16,
              bottom: _sheetHeight + 12,
              child: _CurrentLocationPill(controller: controller),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _MeasureSize(
                onChange: (size) {
                  if ((size.height - _sheetHeight).abs() > 1) {
                    setState(() => _sheetHeight = size.height);
                  }
                },
                child: _Sheet(controller: controller),
              ),
            ),
            Obx(() => controller.searchOpen.value
                ? Positioned.fill(child: _SearchPanel(controller: controller))
                : const SizedBox.shrink()),
          ],
        ),
      ),
    );
  }
}

class _SearchTrigger extends StatelessWidget {
  const _SearchTrigger({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: RapidColors.surface,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x1F101828),
                  blurRadius: 14,
                  offset: Offset(0, 4)),
            ],
          ),
          child: Row(
            children: [
              PhosphorIcon(PhosphorIconsRegular.magnifyingGlass,
                  size: 17, color: RapidColors.inkMuted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.locationSetupStreetHint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RapidTextStyles.body
                      .copyWith(fontSize: 14, color: RapidColors.inkMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton(
      {required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: RapidColors.surface,
        shape: const CircleBorder(),
        elevation: 2,
        shadowColor: const Color(0x55000000),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 46,
            height: 46,
            child: Center(
                child: PhosphorIcon(icon, size: 20, color: RapidColors.ink)),
          ),
        ),
      ),
    );
  }
}

/// On the map, where it acts.
class _CurrentLocationPill extends StatelessWidget {
  const _CurrentLocationPill({required this.controller});

  final LocationSetupController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final busy = controller.isLoading.value;
      return Semantics(
        button: true,
        label: context.l10n.locationSetupUseCurrent,
        child: Material(
          color: RapidColors.surface,
          borderRadius: BorderRadius.circular(999),
          elevation: 3,
          shadowColor: const Color(0x44000000),
          child: InkWell(
            onTap: busy ? null : controller.useCurrentLocation,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 11, 14, 11),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (busy)
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: RapidColors.primary),
                    )
                  else
                    PhosphorIcon(PhosphorIconsBold.crosshair,
                        size: 18, color: RapidColors.primary),
                  const SizedBox(width: 7),
                  ExcludeSemantics(
                    child: Text(
                      context.l10n.locationSetupCurrentShort,
                      style: RapidTextStyles.captionBold
                          .weight(FontWeight.w800)
                          .copyWith(fontSize: 13, color: RapidColors.primary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.controller});

  final LocationSetupController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 10, 16, bottom + 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
              color: Color(0x1A101828), blurRadius: 24, offset: Offset(0, -8)),
        ],
      ),
      child: Obx(() {
        final place = controller.selectedPlace.value;
        final resolving = controller.isResolvingMap.value;
        final outside = controller.pinOutside.value == true;
        final error = controller.errorMessage.value;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: RapidColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(l10n.locationSetupTitle,
                style: RapidTextStyles.title
                    .weight(FontWeight.w800)
                    .copyWith(fontSize: 20, letterSpacing: -0.3)),
            const SizedBox(height: 3),
            Text(l10n.locationSetupPinHint,
                style: RapidTextStyles.caption.copyWith(fontSize: 13)),
            const SizedBox(height: 14),
            outside && place != null && !resolving
                ? _OutsideCard(controller: controller, place: place)
                : _PlaceCard(
                    place: place,
                    resolving: resolving,
                    inside: controller.pinZone.value != null,
                  ),
            if (error.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(error,
                  style: RapidTextStyles.caption
                      .copyWith(fontSize: 12.5, color: RapidColors.danger)),
            ],
            const SizedBox(height: 14),
            RapidButton(
              label: controller.isLoading.value
                  ? l10n.commonSaving
                  : l10n.locationSetupConfirm,
              loading: controller.isLoading.value,
              onPressed:
                  controller.canConfirm ? controller.confirmSelected : null,
            ),
            _SheetFooter(controller: controller),
          ],
        );
      }),
    );
  }
}

/// The address under the pin, and "We deliver here" when a zone holds it.
class _PlaceCard extends StatelessWidget {
  const _PlaceCard(
      {required this.place, required this.resolving, required this.inside});

  final ResolvedPlace? place;
  final bool resolving;
  final bool inside;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final place = this.place;
    final title = resolving
        ? l10n.locationSetupFindingAddress
        : place == null
            ? l10n.locationSetupMovePin
            : (place.line1.isNotEmpty
                ? place.line1
                : withoutPlusCode(place.formattedAddress));
    final subtitle = !resolving && place != null
        ? [place.city, if (place.line1.isEmpty) null]
            .whereType<String>()
            .where((s) => s.isNotEmpty)
            .join(', ')
        : '';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RapidColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: resolving
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: RapidColors.primary),
                  )
                : PhosphorIcon(PhosphorIconsFill.mapPin,
                    size: 18,
                    color: place == null
                        ? RapidColors.inkMuted
                        : RapidColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: RapidTextStyles.bodyMedium
                      .weight(place == null || resolving
                          ? FontWeight.w500
                          : FontWeight.w800)
                      .copyWith(
                        fontSize: 14.5,
                        color: place == null || resolving
                            ? RapidColors.inkMuted
                            : RapidColors.ink,
                      ),
                ),
                if (subtitle.isNotEmpty)
                  Text(subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RapidTextStyles.caption.copyWith(fontSize: 12.5)),
                if (inside && place != null && !resolving) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: RapidColors.successSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PhosphorIcon(PhosphorIconsBold.check,
                            size: 12, color: RapidColors.success),
                        const SizedBox(width: 5),
                        Text(l10n.locationSetupDeliverHere,
                            style: RapidTextStyles.captionBold.copyWith(
                                fontSize: 12, color: RapidColors.success)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Pin outside every zone: say so, and offer the nearest one.
class _OutsideCard extends StatelessWidget {
  const _OutsideCard({required this.controller, required this.place});

  final LocationSetupController controller;
  final ResolvedPlace place;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final nearest = controller.nearestZone;
    final where =
        place.line1.isNotEmpty ? place.line1 : withoutPlusCode(place.city);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: RapidColors.warningSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RapidColors.warning.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: PhosphorIcon(PhosphorIconsBold.warningCircle,
                size: 18, color: RapidColors.warning),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.locationSetupNotHereTitle,
                    style: RapidTextStyles.bodyMedium
                        .weight(FontWeight.w800)
                        .copyWith(fontSize: 14.5)),
                const SizedBox(height: 1),
                Text(
                  [where, l10n.locationSetupNotHereBody]
                      .where((s) => s.isNotEmpty)
                      .join(' · '),
                  style: RapidTextStyles.caption.copyWith(fontSize: 12.5),
                ),
                if (nearest != null) ...[
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => controller.goToZone(nearest),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: RapidColors.surface,
                      foregroundColor: RapidColors.ink,
                      side: BorderSide(color: RapidColors.border),
                      shape: const StadiumBorder(),
                      minimumSize: const Size(0, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(l10n.locationSetupGoToZone(nearest.name),
                        style: RapidTextStyles.captionBold
                            .weight(FontWeight.w800)
                            .copyWith(fontSize: 12.5)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Guests: sign in for saved addresses. Signed in with saved addresses:
/// pick one instead of dragging.
class _SheetFooter extends StatelessWidget {
  const _SheetFooter({required this.controller});

  final LocationSetupController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (controller.signedIn) {
      if (controller.savedAddresses.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: TextButton(
          onPressed: controller.openSearch,
          child: Text(l10n.locationSetupUseSaved,
              style: RapidTextStyles.captionBold
                  .copyWith(fontSize: 13.5, color: RapidColors.accentStrong)),
        ),
      );
    }
    if (controller.fromPicker) return const SizedBox.shrink();

    // "Have an account? {signIn} for your saved addresses", with the
    // placeholder as the link, wherever the language puts it.
    final line = l10n.locationSetupSignInLine('\u0000');
    final parts = line.split('\u0000');
    final base = RapidTextStyles.caption
        .copyWith(fontSize: 13, color: RapidColors.inkMuted);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text.rich(
        TextSpan(
          style: base,
          children: [
            TextSpan(text: parts.first),
            TextSpan(
              text: l10n.guestHaveAccount,
              style: base.weight(FontWeight.w800).copyWith(
                    color: RapidColors.primary,
                  ),
              recognizer: TapGestureRecognizer()
                ..onTap = () => AppNav.toNamed(AppRoutes.auth),
            ),
            if (parts.length > 1) TextSpan(text: parts.last),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// Search, full screen: current location first, results, saved addresses,
/// then the zones to jump to.
class _SearchPanel extends StatelessWidget {
  const _SearchPanel({required this.controller});

  final LocationSetupController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Material(
      color: RapidColors.surface,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  RapidIconButton(
                    subtle: true,
                    icon: PhosphorIcon(context.backArrow),
                    onTap: controller.closeSearch,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: controller.searchController,
                      focusNode: controller.searchFocus,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      style: RapidTextStyles.body.copyWith(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: l10n.locationSetupStreetHint,
                        hintStyle: RapidTextStyles.body.copyWith(
                            fontSize: 14, color: RapidColors.inkMuted),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.all(12),
                          child: PhosphorIcon(
                              PhosphorIconsRegular.magnifyingGlass,
                              size: 17,
                              color: RapidColors.inkMuted),
                        ),
                        isDense: true,
                        filled: true,
                        fillColor: RapidColors.surface,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 13),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: RapidColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: RapidColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                              color: RapidColors.primary, width: 1.5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                final suggestions = controller.suggestions.toList();
                final saved = controller.savedAddresses.toList();
                final zones = controller.zones
                    .where((z) => z.centerLat != null && z.centerLng != null)
                    .toList();
                return ListView(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, keyboard + 24),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  children: [
                    _PanelRow(
                      icon: PhosphorIconsBold.crosshair,
                      accent: true,
                      title: l10n.locationSetupUseCurrent,
                      subtitle: l10n.locationSetupCurrentHint,
                      onTap: controller.useCurrentLocation,
                    ),
                    if (controller.isSearching.value && suggestions.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: RapidColors.primary),
                          ),
                        ),
                      ),
                    if (suggestions.isNotEmpty) ...[
                      _PanelLabel(l10n.locationSetupResults),
                      for (final p in suggestions)
                        _PanelRow(
                          icon: PhosphorIconsFill.mapPin,
                          title: p.mainText,
                          subtitle: p.secondaryText,
                          onTap: () => controller.selectPrediction(p),
                        ),
                    ],
                    if (saved.isNotEmpty) ...[
                      _PanelLabel(l10n.locationSetupSavedAddresses),
                      for (final a in saved)
                        _PanelRow(
                          icon: controller.iconForLabel(a.label),
                          title: addressLabelDisplay(l10n, a.label),
                          subtitle: a.subtitle,
                          onTap: () {
                            controller.closeSearch();
                            controller.confirmSavedAddress(a);
                          },
                        ),
                    ],
                    if (zones.isNotEmpty) ...[
                      _PanelLabel(l10n.locationSetupWhereWeDeliver),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final z in zones)
                            ActionChip(
                              label: Text(z.name),
                              labelStyle: RapidTextStyles.captionBold
                                  .copyWith(fontSize: 13),
                              backgroundColor: RapidColors.surface,
                              side: BorderSide(color: RapidColors.border),
                              shape: const StadiumBorder(),
                              onPressed: () => controller.goToZone(z),
                            ),
                        ],
                      ),
                    ],
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _PanelLabel extends StatelessWidget {
  const _PanelLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Text(
        text.toUpperCase(),
        style: RapidTextStyles.captionBold.weight(FontWeight.w800).copyWith(
            fontSize: 11.5, letterSpacing: 0.4, color: RapidColors.inkMuted),
      ),
    );
  }
}

class _PanelRow extends StatelessWidget {
  const _PanelRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.accent = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: RapidColors.surface2)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accent ? RapidColors.accentSoft : RapidColors.surface2,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: PhosphorIcon(icon,
                    size: 17,
                    color: accent ? RapidColors.primary : RapidColors.inkMuted),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RapidTextStyles.bodyMedium
                          .weight(FontWeight.w700)
                          .copyWith(
                            fontSize: 14,
                            color:
                                accent ? RapidColors.primary : RapidColors.ink,
                          )),
                  if (subtitle != null && subtitle.isNotEmpty)
                    Text(subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RapidTextStyles.caption.copyWith(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reports its child's size after layout (the sheet's height feeds the
/// map padding and the pin position).
class _MeasureSize extends SingleChildRenderObjectWidget {
  const _MeasureSize({required this.onChange, required super.child});

  final ValueChanged<Size> onChange;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasureSize(onChange);

  @override
  void updateRenderObject(
      BuildContext context, _RenderMeasureSize renderObject) {
    renderObject.onChange = onChange;
  }
}

class _RenderMeasureSize extends RenderProxyBox {
  _RenderMeasureSize(this.onChange);

  ValueChanged<Size> onChange;
  Size? _last;

  @override
  void performLayout() {
    super.performLayout();
    final size = this.size;
    if (_last == size) return;
    _last = size;
    WidgetsBinding.instance.addPostFrameCallback((_) => onChange(size));
  }
}
