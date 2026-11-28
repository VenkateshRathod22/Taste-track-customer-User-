import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/address_label.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/location/models/place_models.dart';
import '../../../core/navigation/app_nav.dart';
import '../controllers/address_form_controller.dart';

/// Add / edit a saved address, map first: the pin is the address (street,
/// city and coordinates come from it, or from search, which moves the map).
/// Building, floor, flat, street details, the rider note and the type are
/// typed in below.
class AddressFormScreen extends GetView<AddressFormController> {
  const AddressFormScreen({super.key, this.controllerTag});

  /// Per-page controller tag (see the route's binding).
  final String? controllerTag;

  @override
  String? get tag => controllerTag;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fullMap =
        (MediaQuery.sizeOf(context).height * 0.42).clamp(260.0, 380.0);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Column(
          children: [
            // ── the map: the pin is the address ──────────────────────────
            // It gives way to the keyboard while a detail is typed; search
            // keeps it full height for the suggestions.
            ListenableBuilder(
              listenable: controller.searchFocus,
              builder: (context, child) => AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                height: keyboardOpen && !controller.searchFocus.hasFocus
                    ? MediaQuery.paddingOf(context).top + 140
                    : fullMap,
                child: child,
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(
                          target: controller.mapCenter, zoom: 17),
                      onMapCreated: controller.onMapCreated,
                      onCameraMove: controller.onCameraMove,
                      onCameraIdle: controller.onCameraIdle,
                      myLocationEnabled: true,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                      compassEnabled: false,
                      mapToolbarEnabled: false,
                      rotateGesturesEnabled: false,
                      tiltGesturesEnabled: false,
                    ),
                  ),
                  // Fixed pin; the map moves underneath.
                  IgnorePointer(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 40),
                        child: PhosphorIcon(PhosphorIconsFill.mapPin,
                            size: 44, color: RapidColors.primary),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    end: 12,
                    bottom: 12,
                    child: _MapButton(
                      icon: PhosphorIconsBold.crosshair,
                      color: RapidColors.primary,
                      label: l10n.locationSetupUseCurrent,
                      onTap: controller.locateMe,
                    ),
                  ),
                  // Keeps the status bar readable over the map.
                  PositionedDirectional(
                    start: 0,
                    end: 0,
                    top: 0,
                    height: MediaQuery.paddingOf(context).top + 64,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              RapidColors.surface.withValues(alpha: 0.9),
                              RapidColors.surface.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Back, search and delete over the map.
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              _MapButton(
                                icon: context.backArrow,
                                label: l10n.commonBack,
                                onTap: AppNav.back,
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: _buildSearchField(l10n)),
                              if (controller.isEditing) ...[
                                const SizedBox(width: 8),
                                Obx(() => controller.isDeleting.value
                                    ? const SizedBox(
                                        width: 40,
                                        height: 40,
                                        child: Center(
                                          child: SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2),
                                          ),
                                        ),
                                      )
                                    : _MapButton(
                                        icon: PhosphorIconsRegular.trash,
                                        color: RapidColors.danger,
                                        label: l10n.commonDelete,
                                        onTap: () => _confirmDelete(context),
                                      )),
                              ],
                            ],
                          ),
                          Obx(() => controller.showSuggestions.value
                              ? _buildSuggestions()
                              : const SizedBox.shrink()),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // ── the details ───────────────────────────────────────────────
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                children: [
                  _buildPinAddress(l10n),
                  const SizedBox(height: 18),
                  _label(l10n.addressBuildingLabel),
                  _buildTextField(
                    controller.buildingController,
                    hint: l10n.addressBuildingHint,
                    icon: PhosphorIconsRegular.buildings,
                    maxLength: 120,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label(l10n.addressFloorLabel),
                            _buildTextField(
                              controller.floorController,
                              hint: '3',
                              icon: PhosphorIconsRegular.stack,
                              maxLength: 20,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label(l10n.addressFlatLabel),
                            _buildTextField(
                              controller.flatController,
                              hint: '12B',
                              icon: PhosphorIconsRegular.door,
                              maxLength: 40,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _label(l10n.addressMoreDetailsLabel),
                  _buildTextField(
                    controller.line2Controller,
                    hint: l10n.addressStreetDetailsHint,
                    icon: PhosphorIconsRegular.signpost,
                    maxLength: 255,
                  ),
                  const SizedBox(height: 12),
                  _label(l10n.addressNoteLabel),
                  _buildTextField(
                    controller.notesController,
                    hint: l10n.addressNoteHint,
                    icon: PhosphorIconsRegular.note,
                    maxLength: AddressFormController.notesMaxLength,
                  ),
                  const SizedBox(height: 18),
                  _label(l10n.addressSaveAs),
                  _buildLabelChips(l10n),
                  Obx(() => controller.isCustomLabel
                      ? Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: _buildTextField(
                            controller.customLabelController,
                            hint: l10n.addressCustomLabelHint,
                            icon: PhosphorIconsRegular.tag,
                            maxLength: AddressFormController.labelMaxLength,
                          ),
                        )
                      : const SizedBox.shrink()),
                  const SizedBox(height: 16),
                  _buildDefaultToggle(l10n),
                  Obx(() => controller.errorMessage.value.isEmpty
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: Text(
                            controller.errorMessage.value,
                            style: RapidTextStyles.caption.copyWith(
                                color: RapidColors.danger, fontSize: 12.5),
                          ),
                        )),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: RapidColors.surface,
          border: Border(top: BorderSide(color: RapidColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Obx(
              () => RapidButton(
                label: controller.isEditing
                    ? context.l10n.addressSaveChanges
                    : context.l10n.addressSave,
                loading: controller.isSaving.value,
                onPressed: controller.canSave && !controller.isResolving.value
                    ? controller.save
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The address at the pin, under the map.
  Widget _buildPinAddress(AppLocalizations l10n) {
    return Obx(() {
      final resolving = controller.isResolving.value;
      final text = controller.pinAddress.value;
      return Row(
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
                    size: 18, color: RapidColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resolving
                      ? l10n.locationSetupFindingAddress
                      : (text.isEmpty
                          ? l10n.locationSetupMovePin
                          : withoutPlusCode(text)),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: RapidTextStyles.bodyMedium
                      .weight(FontWeight.w700)
                      .copyWith(fontSize: 14.5, color: RapidColors.ink),
                ),
                Text(l10n.addressPinHelp,
                    style: RapidTextStyles.caption.copyWith(fontSize: 12)),
              ],
            ),
          ),
        ],
      );
    });
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.addressDeleteTitle,
            style: RapidTextStyles.subhead),
        content: Text(
          context.l10n.addressDeleteBody,
          style: RapidTextStyles.body.copyWith(color: RapidColors.inkMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.commonCancel,
                style: RapidTextStyles.bodyMedium),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              context.l10n.commonDelete,
              style: RapidTextStyles.bodyMedium
                  .copyWith(color: RapidColors.danger),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) await controller.deleteAddress();
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: RapidTextStyles.captionBold.copyWith(fontSize: 12.5),
      ),
    );
  }

  Widget _buildSearchField(AppLocalizations l10n) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
              color: Color(0x22000000), blurRadius: 10, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          PhosphorIcon(
            PhosphorIconsRegular.magnifyingGlass,
            size: 18,
            color: RapidColors.inkMuted,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller.searchController,
              focusNode: controller.searchFocus,
              style: RapidTextStyles.body.copyWith(fontSize: 14),
              cursorColor: RapidColors.primary,
              decoration: RapidInputDecoration.borderless(
                hintText: l10n.addressSearchHint,
                hintStyle: RapidTextStyles.body.copyWith(
                  fontSize: 14.5,
                  color: RapidColors.inkMuted,
                ),
              ),
            ),
          ),
          Obx(() => controller.isSearching.value
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const SizedBox.shrink()),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      constraints: const BoxConstraints(maxHeight: 220),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
              color: Color(0x22000000), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: ListView(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        children: [
          for (final prediction in controller.suggestions)
            _SuggestionRow(
              prediction: prediction,
              onTap: () => controller.selectPrediction(prediction),
            ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController textController, {
    required String hint,
    required IconData icon,
    int? maxLength,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: RapidColors.surface2,
        borderRadius: RapidRadius.brLg,
      ),
      child: Row(
        children: [
          PhosphorIcon(icon, size: 18, color: RapidColors.inkMuted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: textController,
              style: RapidTextStyles.body.copyWith(fontSize: 14.5),
              cursorColor: RapidColors.primary,
              textCapitalization: TextCapitalization.sentences,
              maxLength: maxLength,
              decoration: RapidInputDecoration.borderless(
                hintText: hint,
                hintStyle: RapidTextStyles.body.copyWith(
                  fontSize: 14.5,
                  color: RapidColors.inkMuted,
                ),
              ).copyWith(counterText: ''),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabelChips(AppLocalizations l10n) {
    return Obx(
      () => Row(
        children: [
          for (final preset in AddressFormController.presetLabels) ...[
            _LabelChip(
              label: addressLabelDisplay(l10n, preset),
              selected: controller.label.value == preset,
              onTap: () => controller.selectLabel(preset),
            ),
            const SizedBox(width: 8),
          ],
          _LabelChip(
            label: l10n.addressLabelOther,
            selected: controller.isCustomLabel,
            onTap: () => controller.selectLabel(''),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultToggle(AppLocalizations l10n) {
    return Obx(
      () => GestureDetector(
        onTap: () =>
            controller.makeDefault.value = !controller.makeDefault.value,
        behavior: HitTestBehavior.opaque,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.addressSetDefault,
                      style: RapidTextStyles.bodyMedium),
                  const SizedBox(height: 2),
                  Text(
                    l10n.addressSetDefaultBody,
                    style: RapidTextStyles.caption.copyWith(fontSize: 12.5),
                  ),
                ],
              ),
            ),
            Switch.adaptive(
              value: controller.makeDefault.value,
              activeTrackColor: RapidColors.primary,
              onChanged: (value) => controller.makeDefault.value = value,
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({required this.prediction, required this.onTap});

  final PlacePrediction prediction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            PhosphorIcon(PhosphorIconsRegular.mapPin,
                size: 16, color: RapidColors.inkMuted),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prediction.mainText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: RapidTextStyles.bodyMedium.copyWith(fontSize: 13.5),
                  ),
                  if (prediction.secondaryText != null &&
                      prediction.secondaryText!.isNotEmpty)
                    Text(
                      prediction.secondaryText!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RapidTextStyles.caption.copyWith(fontSize: 12),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabelChip extends StatelessWidget {
  const _LabelChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? RapidColors.accentSoft : RapidColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? RapidColors.primary : RapidColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: RapidTextStyles.captionBold.copyWith(
            fontSize: 13,
            color: selected ? RapidColors.primary : RapidColors.ink,
          ),
        ),
      ),
    );
  }
}

/// Round white button floating on the map.
class _MapButton extends StatelessWidget {
  const _MapButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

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
            width: 44,
            height: 44,
            child: Center(
              child:
                  PhosphorIcon(icon, size: 19, color: color ?? RapidColors.ink),
            ),
          ),
        ),
      ),
    );
  }
}
