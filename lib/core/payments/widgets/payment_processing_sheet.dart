import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../i18n/l10n.dart';
import '../models/payment_models.dart';
import '../payment_repository.dart';

/// A payment the provider hasn't settled yet (pending / processing, common
/// with hosted gateways like bKash or MyFatoorah) is neither a success nor a
/// failure. Offering "retry" there starts a second charge, so instead the
/// customer sees "payment processing" with a way to check again.
///
/// Returns [result] untouched when it is already settled; otherwise shows the
/// sheet and returns the latest result — settled once the server says so, or
/// still unsettled if the customer closed the sheet.
Future<PaymentResult> settleOrWaitForPayment(PaymentResult result) async {
  if (!result.isUnsettled || result.reference == null) return result;

  final latest = await Get.bottomSheet<PaymentResult>(
    PaymentProcessingSheet(initial: result),
    isDismissible: false,
    enableDrag: false,
    backgroundColor: RapidColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
  );
  return latest ?? result;
}

class PaymentProcessingSheet extends StatefulWidget {
  const PaymentProcessingSheet({super.key, required this.initial, this.verify});

  final PaymentResult initial;

  /// Defaults to [PaymentRepository.verify]; injectable for tests.
  final Future<PaymentResult> Function(String reference)? verify;

  @override
  State<PaymentProcessingSheet> createState() => _PaymentProcessingSheetState();
}

class _PaymentProcessingSheetState extends State<PaymentProcessingSheet> {
  late PaymentResult _result = widget.initial;
  bool _checking = false;
  String? _error;

  Future<void> _check() async {
    final reference = _result.reference;
    if (reference == null || _checking) return;
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      final verify = widget.verify ?? Get.find<PaymentRepository>().verify;
      final latest = await verify(reference);
      if (!mounted) return;
      if (!latest.isUnsettled) {
        Navigator.of(context).pop(latest);
        return;
      }
      setState(() => _result = latest);
    } catch (_) {
      if (mounted) setState(() => _error = l10n.payCheckFailed);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: PhosphorIcon(PhosphorIconsDuotone.hourglass,
                  size: 44, color: RapidColors.warning),
            ),
            const SizedBox(height: 14),
            Text(l10n.payProcessingTitle,
                textAlign: TextAlign.center,
                style: RapidTextStyles.sectionTitle.copyWith(fontSize: 18)),
            const SizedBox(height: 8),
            Text(l10n.payProcessingBody,
                textAlign: TextAlign.center,
                style: RapidTextStyles.caption.copyWith(height: 1.45)),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!,
                  textAlign: TextAlign.center,
                  style: RapidTextStyles.caption
                      .copyWith(color: RapidColors.danger)),
            ],
            const SizedBox(height: 20),
            RapidButton(
              label: l10n.payCheckAgain,
              loading: _checking,
              onPressed: _checking ? null : _check,
            ),
            const SizedBox(height: 8),
            RapidButton(
              label: l10n.payCheckLater,
              variant: RapidButtonVariant.ghost,
              onPressed:
                  _checking ? null : () => Navigator.of(context).pop(_result),
            ),
          ],
        ),
      ),
    );
  }
}
