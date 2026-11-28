import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/payments/models/payment_models.dart';
import '../../../core/payments/payment_repository.dart';

/// Chooses how to pay an existing, unpaid order — from the orders list or
/// the tracking screen. One enabled gateway goes straight through; several
/// get a quick chooser. Null when nothing was chosen (or none is enabled, in
/// which case the customer has already been told).
///
/// [currency] is the order's (or parcel's) currency: gateways that can't
/// charge it are left out.
Future<PaymentGatewayOption?> pickOrderGateway(BuildContext context,
    {String? currency}) async {
  final l10n = context.l10n;

  List<PaymentGatewayOption> gateways;
  try {
    gateways =
        (await Get.find<PaymentRepository>().fetchMethods(currency: currency))
            .gateways
            .where((g) => g.supports(currency))
            .toList(growable: false);
  } catch (_) {
    RapidToast.error(l10n.common2NetworkError);
    return null;
  }
  if (!context.mounted) return null;
  if (gateways.isEmpty) {
    RapidToast.warning(l10n.paymentNoMethods);
    return null;
  }
  if (gateways.length == 1) return gateways.first;

  return showModalBottomSheet<PaymentGatewayOption>(
    context: context,
    backgroundColor: RapidColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: Text(l10n.trackingChooseMethod,
                style: RapidTextStyles.sectionTitle),
          ),
          for (final gateway in gateways)
            ListTile(
              leading: PhosphorIcon(PhosphorIconsRegular.creditCard,
                  color: RapidColors.ink),
              title: Text(gateway.label, style: RapidTextStyles.bodyMedium),
              trailing: PhosphorIcon(context.forwardCaret,
                  size: 14, color: RapidColors.inkMuted),
              onTap: () => Navigator.of(sheetContext).pop(gateway),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
