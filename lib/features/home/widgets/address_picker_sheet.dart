import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/auth/auth_repository.dart';
import '../../../core/i18n/address_label.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/location/models/place_models.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/routes/app_routes.dart';
import '../controllers/address_picker_controller.dart';
import 'rapid_shimmer.dart';

class AddressPickerSheet extends StatelessWidget {
  const AddressPickerSheet({required this.controller, super.key});

  final AddressPickerController controller;

  /// Completes once the customer is done — including the add-address flow
  /// when they picked "Add new address", so callers (checkout) can reload
  /// right after it rather than while it's still open.
  static Future<void> show() async {
    final pickerController = AddressPickerController();
    pickerController.onInit();

    final result = await Get.bottomSheet<Object?>(
      AddressPickerSheet(controller: pickerController),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );

    pickerController.onClose();

    if (result is SavedAddress) {
      // Edit (or add the missing pin to) a saved address.
      await AppNav.toAddressForm(address: result);
    } else if (result == addressPickerAddNew) {
      if (Get.find<AuthRepository>().isLoggedIn) {
        // The full form: label, apartment/floor, rider notes and the default
        // toggle — starting as the delivery address, since that is what the
        // customer is choosing here. Checkout reloads once this returns.
        await AppNav.toAddressForm(makeDefault: true);
      } else {
        // No account to save to yet: location setup pops with a result when
        // opened from the picker.
        await AppNav.toNamed<Object?>(AppRoutes.locationSetup, arguments: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.82,
      ),
      margin: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: RapidColors.border,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(context.l10n.homeDeliverTo,
                        style: RapidTextStyles.bodyMedium
                            .weight(FontWeight.w800)
                            .copyWith(fontSize: 18, color: RapidColors.ink)),
                  ),
                  RapidIconButton(
                    subtle: true,
                    icon: const PhosphorIcon(PhosphorIconsRegular.x),
                    onTap: Get.back,
                  ),
                ],
              ),
            ),
            Flexible(
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.savedAddresses.isEmpty) {
                  return const _PickerShimmer();
                }

                final activeId = controller.activeId;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  shrinkWrap: true,
                  children: [
                    _CurrentLocationTile(
                      isLoading: controller.isLocating.value,
                      onTap: controller.isLocating.value
                          ? null
                          : controller.useCurrentLocation,
                    ),
                    const SizedBox(height: 16),
                    if (controller.savedAddresses.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          context.l10n.locationSetupSavedAddresses,
                          style: RapidTextStyles.captionBold
                              .weight(FontWeight.w700)
                              .copyWith(
                                  fontSize: 12.5, color: RapidColors.inkMuted),
                        ),
                      ),
                      for (final address in controller.savedAddresses)
                        _AddressTile(
                          address: address,
                          icon: controller.iconForLabel(address.label),
                          isActive: address.id == activeId,
                          reach: controller.reach[address.id] ??
                              AddressReach.checking,
                          onTap: controller.isLoading.value
                              ? null
                              : () => controller.selectAddress(address),
                          onEdit: () => controller.editAddress(address),
                        ),
                    ] else if (!controller.isLoading.value) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          context.l10n.homeNoSavedAddresses,
                          style: RapidTextStyles.caption.copyWith(fontSize: 13),
                        ),
                      ),
                    ],
                    if (controller.errorMessage.value.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        controller.errorMessage.value,
                        style: RapidTextStyles.caption.copyWith(
                            fontSize: 12.5, color: RapidColors.danger),
                      ),
                    ],
                    const SizedBox(height: 4),
                    _AddRow(onTap: controller.addNewAddress),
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

/// "Use my current location": a plain row, not a filled banner.
class _CurrentLocationTile extends StatelessWidget {
  const _CurrentLocationTile({
    required this.isLoading,
    required this.onTap,
  });

  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RapidColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: RapidColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              SizedBox(
                width: 36,
                height: 36,
                child: Center(
                  child: isLoading
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: RapidColors.primary),
                        )
                      : PhosphorIcon(PhosphorIconsBold.crosshair,
                          size: 20, color: RapidColors.primary),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.locationSetupUseCurrent,
                  style: RapidTextStyles.bodyMedium
                      .weight(FontWeight.w700)
                      .copyWith(fontSize: 14, color: RapidColors.primary),
                ),
              ),
              PhosphorIcon(context.forwardCaret,
                  size: 16, color: RapidColors.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// One saved address: icon, label (+ "Delivering here" / "Default"), the
/// address and the flat/floor/building line; greyed with a reason when we
/// can't deliver there; an edit button on the end.
class _AddressTile extends StatelessWidget {
  const _AddressTile({
    required this.address,
    required this.icon,
    required this.isActive,
    required this.reach,
    required this.onTap,
    required this.onEdit,
  });

  final SavedAddress address;
  final IconData icon;
  final bool isActive;
  final AddressReach reach;
  final VoidCallback? onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final outOfArea = reach == AddressReach.outOfArea;
    final noPin = reach == AddressReach.noPin;
    final dim = outOfArea;
    final door = [
      if (address.apartment != null) address.apartment!,
      if (address.floor != null) address.floor!,
      if (address.building != null) address.building!,
    ].join(' · ');
    final note = outOfArea
        ? l10n.homeAddressOutOfArea
        : noPin
            ? l10n.homeAddressAddPin
            : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: isActive ? RapidColors.surface2 : RapidColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isActive ? RapidColors.ink : RapidColors.border,
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: outOfArea ? null : onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 4, 10),
            child: Opacity(
              opacity: dim ? 0.55 : 1,
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color:
                          isActive ? RapidColors.surface : RapidColors.surface2,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child:
                          PhosphorIcon(icon, size: 18, color: RapidColors.ink),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                addressLabelDisplay(l10n, address.label),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: RapidTextStyles.bodyMedium
                                    .weight(FontWeight.w700)
                                    .copyWith(
                                        fontSize: 14, color: RapidColors.ink),
                              ),
                            ),
                            if (isActive) ...[
                              const SizedBox(width: 6),
                              _Tag(
                                  label: l10n.homeAddressDeliveringHere,
                                  color: RapidColors.success),
                            ] else if (address.isDefault) ...[
                              const SizedBox(width: 6),
                              _Tag(
                                  label: l10n.homeAddressDefault,
                                  color: RapidColors.inkMuted),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          address.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              RapidTextStyles.caption.copyWith(fontSize: 12.5),
                        ),
                        if (door.isNotEmpty)
                          Text(
                            door,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                RapidTextStyles.caption.copyWith(fontSize: 12),
                          ),
                        if (note != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              note,
                              style: RapidTextStyles.caption
                                  .weight(FontWeight.w700)
                                  .copyWith(
                                    fontSize: 12,
                                    color: noPin
                                        ? RapidColors.warning
                                        : RapidColors.danger,
                                  ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (reach == AddressReach.checking)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 1.6),
                      ),
                    ),
                  Semantics(
                    button: true,
                    label: l10n.homeAddressEdit,
                    child: IconButton(
                      onPressed: onEdit,
                      icon: PhosphorIcon(PhosphorIconsRegular.pencilSimple,
                          size: 18, color: RapidColors.inkMuted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: RapidTextStyles.captionBold
            .weight(FontWeight.w700)
            .copyWith(fontSize: 11, height: 1.4, color: color),
      ),
    );
  }
}

/// "+ Add new address" as a compact row.
class _AddRow extends StatelessWidget {
  const _AddRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 36,
              child: Center(
                child: PhosphorIcon(PhosphorIconsBold.plus,
                    size: 18, color: RapidColors.primary),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              context.l10n.homeAddNewAddress,
              style: RapidTextStyles.bodyMedium
                  .weight(FontWeight.w700)
                  .copyWith(fontSize: 14, color: RapidColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}

/// The sheet's shape while addresses load: the current-location tile, the
/// "Saved addresses" label, two address rows and the add button.
class _PickerShimmer extends StatelessWidget {
  const _PickerShimmer();

  @override
  Widget build(BuildContext context) {
    Widget row() => Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: RapidRadius.brLg,
            border: Border.all(color: RapidColors.border),
          ),
          child: const Row(
            children: [
              ShimmerBlock(width: 38, height: 38, radius: 10),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBlock(width: 110, height: 14, radius: 6),
                    SizedBox(height: 8),
                    ShimmerBlock(height: 12, radius: 6),
                  ],
                ),
              ),
            ],
          ),
        );
    return RapidShimmer(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShimmerBlock(height: 52, radius: 16),
            const SizedBox(height: 16),
            const ShimmerBlock(width: 120, height: 12, radius: 6),
            const SizedBox(height: 12),
            row(),
            row(),
            const SizedBox(height: 4),
            const ShimmerBlock(height: 52, radius: 14),
          ],
        ),
      ),
    );
  }
}
