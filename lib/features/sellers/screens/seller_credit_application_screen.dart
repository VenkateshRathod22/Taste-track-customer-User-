import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../data/seller_credit_repository.dart';

typedef CreditApplicationSubmit = Future<void> Function(
  Map<String, dynamic> payload,
);

class SellerCreditApplicationScreen extends StatefulWidget {
  const SellerCreditApplicationScreen({
    super.key,
    required this.profileHeader,
    required this.vendorId,
  });

  final Widget profileHeader;
  final String vendorId;

  @override
  State<SellerCreditApplicationScreen> createState() =>
      _SellerCreditApplicationScreenState();
}

class _SellerCreditApplicationScreenState
    extends State<SellerCreditApplicationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();
  final _remarksController = TextEditingController();

  String _creditsType = 'b2b';
  bool _isSubmitting = false;

  late final SellerCreditRepository _creditRepository;
  bool _isSubmitted = false;

  @override
  void initState() {
    super.initState();

    _creditRepository = SellerCreditRepository();
  }

  Future<void> _submitApplication() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await _creditRepository.createCreditRequest(
        vendorId: widget.vendorId,
        creditsType: _creditsType,
        amount: int.parse(_amountController.text.trim()),
        remarks: _remarksController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        _isSubmitted = true;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.creditApplicationSubmitFailed,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Widget _buildSuccessScreen(BuildContext context) {
    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: AppBar(
        backgroundColor: RapidColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: RapidColors.ink,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 100,
                width: 100,
                decoration: BoxDecoration(
                  color: RapidColors.successSoft,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 62,
                    color: RapidColors.success,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                context.l10n.creditApplicationSuccessTitle,
                textAlign: TextAlign.center,
                style: RapidTextStyles.sectionTitle.copyWith(
                  color: RapidColors.ink,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.creditApplicationSuccessDescription,
                textAlign: TextAlign.center,
                style: RapidTextStyles.body.copyWith(
                  color: RapidColors.inkMuted,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: RapidColors.primary,
                    foregroundColor: RapidColors.onPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    context.l10n.creditApplicationBackToStore,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isSubmitted) {
      return _buildSuccessScreen(context);
    }
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: CustomScrollView(
          slivers: [
            // Existing vendor profile header.
            SliverToBoxAdapter(
              child: widget.profileHeader,
            ),

            // Credit application form.
            SliverToBoxAdapter(
              child: Transform.translate(
                offset: const Offset(0, -30),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  child: _buildApplicationForm(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApplicationForm(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RapidColors.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.storeApplyForCreditTitle,
              style: RapidTextStyles.sectionTitle.copyWith(
                color: RapidColors.ink,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              context.l10n.creditApplicationSubtitle,
              style: RapidTextStyles.caption.copyWith(
                color: RapidColors.inkMuted,
              ),
            ),

            const SizedBox(height: 24),

            // Credit type.
            _buildLabel(context.l10n.creditTypeLabel),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: _buildCreditTypeOption(
                    value: 'b2b',
                    label: context.l10n.creditTypeB2b,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildCreditTypeOption(
                    value: 'b2c',
                    label: context.l10n.creditTypeB2c,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // Requested amount.
            _buildLabel(context.l10n.creditAmountLabel),

            const SizedBox(height: 9),

            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: _inputDecoration(
                hint: context.l10n.creditAmountHint,
                prefix: '₹ ',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return context.l10n.creditAmountRequired;
                }

                final amount = int.tryParse(value.trim());

                if (amount == null || amount <= 0) {
                  return context.l10n.creditAmountInvalid;
                }

                return null;
              },
            ),

            const SizedBox(height: 22),

            // Optional remarks.
            _buildLabel(context.l10n.creditRemarksLabel),

            const SizedBox(height: 9),

            TextFormField(
              controller: _remarksController,
              maxLines: 4,
              maxLength: 250,
              decoration: _inputDecoration(
                hint: context.l10n.creditRemarksHint,
              ),
            ),

            const SizedBox(height: 20),

            // Submit button.
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitApplication,
                style: ElevatedButton.styleFrom(
                  backgroundColor: RapidColors.primary,
                  foregroundColor: RapidColors.onPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 21,
                        width: 21,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        context.l10n.creditSubmitButton,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: RapidTextStyles.captionBold.copyWith(
        color: RapidColors.ink,
        fontSize: 14,
      ),
    );
  }

  Widget _buildCreditTypeOption({
    required String value,
    required String label,
  }) {
    final selected = _creditsType == value;

    return InkWell(
      onTap: () {
        setState(() => _creditsType = value);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 15,
        ),
        decoration: BoxDecoration(
          color: selected ? RapidColors.successSoft : RapidColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? RapidColors.success : RapidColors.border,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 19,
              color: selected ? RapidColors.success : RapidColors.inkMuted,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                label,
                style: RapidTextStyles.captionBold.copyWith(
                  fontSize: 12,
                  color: selected ? RapidColors.success : RapidColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    String? prefix,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixText: prefix,
      filled: true,
      fillColor: RapidColors.surface2,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: RapidColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: RapidColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: RapidColors.primary),
      ),
    );
  }
}
