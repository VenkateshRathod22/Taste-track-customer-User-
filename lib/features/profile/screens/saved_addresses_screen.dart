import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/address_label.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/location/models/place_models.dart';
import '../../../core/navigation/app_nav.dart';
import '../controllers/saved_addresses_controller.dart';
import '../../home/widgets/page_shimmers.dart';
import '../../home/widgets/module_back_bar.dart';

class SavedAddressesScreen extends GetView<SavedAddressesController> {
  const SavedAddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ModuleBackBar(
                  title: context.l10n.locationSetupSavedAddresses,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                ),
                Expanded(child: Obx(() => _buildBody(context))),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                decoration: BoxDecoration(
                  color: RapidColors.surface.withValues(alpha: 0.95),
                  border: Border(top: BorderSide(color: RapidColors.border)),
                ),
                child: SafeArea(
                  top: false,
                  child: RapidButton(
                    label: context.l10n.addressAddNew,
                    icon: const PhosphorIcon(PhosphorIconsBold.plus),
                    onPressed: _addAddress,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addAddress() async {
    final saved = await AppNav.toAddressForm();
    if (saved == true) await controller.load();
  }

  Future<void> _editAddress(SavedAddress address) async {
    final saved = await AppNav.toAddressForm(address: address);
    if (saved == true) await controller.load();
  }

  Widget _buildBody(BuildContext context) {
    if (controller.isLoading.value && controller.addresses.isEmpty) {
      return const ListShimmer(itemCount: 3);
    }

    if (controller.addresses.isEmpty) {
      return _buildEmpty(context);
    }

    return RefreshIndicator(
      onRefresh: controller.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
        children: [
          if (controller.errorMessage.value.isNotEmpty) _buildError(),
          ...controller.addresses.map((a) => _buildRow(context, a)),
          const SizedBox(height: 4),
          Text(
            context.l10n.addressDefaultHint,
            style: RapidTextStyles.caption.copyWith(fontSize: 12.5),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: RapidColors.dangerSoft,
        borderRadius: RapidRadius.brLg,
      ),
      child: Row(
        children: [
          PhosphorIcon(PhosphorIconsFill.warningCircle,
              size: 18, color: RapidColors.danger),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              controller.errorMessage.value,
              style: RapidTextStyles.caption.copyWith(
                color: RapidColors.danger,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    if (controller.errorMessage.value.isNotEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 48),
          LoadErrorPage(onRetry: controller.load),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 60, 32, 110),
      children: [
        PhosphorIcon(PhosphorIconsRegular.mapPin,
            size: 34, color: RapidColors.inkMuted),
        const SizedBox(height: 14),
        Text(
          context.l10n.addressEmptyTitle,
          textAlign: TextAlign.center,
          style:
              RapidTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          context.l10n.addressEmptyBody,
          textAlign: TextAlign.center,
          style: RapidTextStyles.caption.copyWith(fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildRow(BuildContext context, SavedAddress address) {
    final busy = controller.busyId.value == address.id;

    return GestureDetector(
      onTap: () => controller.setDefault(address),
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: RapidColors.surface,
          borderRadius: RapidRadius.brLg,
          border: Border.all(
            color: address.isDefault ? RapidColors.primary : RapidColors.border,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: RapidColors.accentSoft,
                borderRadius: RapidRadius.brMd,
              ),
              child: PhosphorIcon(_iconFor(address.label),
                  size: 18, color: RapidColors.ink),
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
                          addressLabelDisplay(context.l10n, address.label),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: RapidTextStyles.bodyMedium,
                        ),
                      ),
                      if (address.isDefault) ...[
                        const SizedBox(width: 8),
                        RapidBadge(
                            label: context.l10n.addressDefaultBadge,
                            variant: RapidBadgeVariant.accent),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    address.subtitle,
                    style: RapidTextStyles.body
                        .copyWith(color: RapidColors.inkMuted),
                  ),
                  if (address.notes != null && address.notes!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        PhosphorIcon(PhosphorIconsRegular.note,
                            size: 13, color: RapidColors.inkMuted),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            address.notes!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: RapidTextStyles.caption,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (busy)
              const Padding(
                padding: EdgeInsets.all(9),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              RapidIconButton(
                subtle: true,
                icon: const PhosphorIcon(PhosphorIconsRegular.pencilSimple),
                onTap: () => _editAddress(address),
              ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(String label) {
    return switch (label.toLowerCase()) {
      'home' => PhosphorIconsRegular.house,
      'work' => PhosphorIconsRegular.briefcase,
      _ => PhosphorIconsRegular.mapPin,
    };
  }
}
