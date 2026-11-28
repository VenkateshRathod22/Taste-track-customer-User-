import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/payments/models/payment_models.dart';
import '../../../core/payments/payment_repository.dart';
import '../../home/widgets/module_back_bar.dart';
import 'wallet_screen.dart' show walletCardColor;

/// "Pay in store" (docs/POS_PLAN.md §6.4): a QR the cashier scans at a
/// Taste Tracke store's till. It shows who you are and lets the till take this
/// purchase from your wallet. It lasts five minutes and works once; a new one
/// comes up by itself.
class PayInStoreScreen extends StatefulWidget {
  const PayInStoreScreen({super.key});

  @override
  State<PayInStoreScreen> createState() => _PayInStoreScreenState();
}

class _PayInStoreScreenState extends State<PayInStoreScreen> {
  PosPass? _pass;
  String? _error;
  bool _loading = true;
  Timer? _tick;
  Duration _left = Duration.zero;

  PaymentRepository get _repo => Get.isRegistered<PaymentRepository>()
      ? Get.find<PaymentRepository>()
      : PaymentRepository();

  @override
  void initState() {
    super.initState();
    // Cashiers scan the screen: keep it bright and awake isn't ours to
    // force, but nothing here should move while they do.
    _load();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _onTick() {
    final pass = _pass;
    if (pass == null || !mounted) return;
    final left = pass.expiresAt.difference(DateTime.now());
    if (left.isNegative && !_loading) {
      _load();
      return;
    }
    setState(() => _left = left.isNegative ? Duration.zero : left);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final pass = await _repo.issuePosPass();
      if (!mounted) return;
      setState(() {
        _pass = pass;
        _left = pass.expiresAt.difference(DateTime.now());
      });
    } catch (e) {
      if (mounted) {
        setState(() => _error =
            e is ApiException ? e.message : context.l10n.common2NetworkError);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pass = _pass;
    final minutes = _left.inMinutes;
    final seconds = (_left.inSeconds % 60).toString().padLeft(2, '0');
    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: PageBar(title: l10n.walletPayInStore),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                children: [
                  Text(
                    l10n.walletPayInStoreTitle,
                    textAlign: TextAlign.center,
                    style: RapidTextStyles.title
                        .weight(FontWeight.w800)
                        .copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.walletPayInStoreBody,
                    textAlign: TextAlign.center,
                    style: RapidTextStyles.caption.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: RapidColors.border),
                    ),
                    child: SizedBox(
                      width: 240,
                      height: 240,
                      child: _loading && pass == null
                          ? const Center(child: CircularProgressIndicator())
                          : _error != null && pass == null
                              ? Center(
                                  child: Text(_error!,
                                      textAlign: TextAlign.center,
                                      style: RapidTextStyles.caption))
                              : QrImageView(
                                  data: 'rapidmart-pass:${pass!.code}',
                                  version: QrVersions.auto,
                                  size: 240,
                                  eyeStyle: const QrEyeStyle(
                                      eyeShape: QrEyeShape.square,
                                      color: walletCardColor),
                                  dataModuleStyle: const QrDataModuleStyle(
                                      dataModuleShape: QrDataModuleShape.square,
                                      color: walletCardColor),
                                ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (pass != null) ...[
                    GestureDetector(
                      onLongPress: () =>
                          Clipboard.setData(ClipboardData(text: pass.code)),
                      child: Text(
                        pass.spaced,
                        textDirection: TextDirection.ltr,
                        style: RapidTextStyles.display
                            .weight(FontWeight.w800)
                            .copyWith(fontSize: 26, letterSpacing: 4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.walletPayInStoreExpires('$minutes:$seconds'),
                      style: RapidTextStyles.caption.copyWith(fontSize: 12.5),
                    ),
                  ],
                  const SizedBox(height: 18),
                  TextButton.icon(
                    onPressed: _loading ? null : _load,
                    icon: const PhosphorIcon(
                        PhosphorIconsRegular.arrowClockwise,
                        size: 16),
                    label: Text(l10n.walletPayInStoreNewCode),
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
