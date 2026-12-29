import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../data/credit_kyc_repository.dart';

class CreditKycScreen extends StatefulWidget {
  const CreditKycScreen({
    super.key,
    required this.vendorId,
  });

  final int vendorId;

  @override
  State<CreditKycScreen> createState() => _CreditKycScreenState();
}

class _CreditKycScreenState extends State<CreditKycScreen> {
  static const int _maxFileSize = 10 * 1024 * 1024;

  static const List<String> _allowedExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
    'pdf',
  ];

  final _formKey = GlobalKey<FormState>();

  final _aadhaarController = TextEditingController();
  final _panController = TextEditingController();

  final _repository = CreditKycRepository();

  KycDocumentFile? _aadhaarFront;
  KycDocumentFile? _aadhaarBack;
  KycDocumentFile? _panCard;
  KycDocumentFile? _additional;

  bool _consentAccepted = false;
  bool _isSubmitting = false;

  Map<String, dynamic>? _submittedData;

  @override
  void dispose() {
    _aadhaarController.dispose();
    _panController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _pickDocument(String type) async {
    final l10n = context.l10n;

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: _allowedExtensions,
        withData: true,
        allowMultiple: false,
      );

      if (result == null || !mounted) return;

      final selected = result.files.single;

      if (selected.size > _maxFileSize) {
        _showMessage(l10n.creditKycFileTooLarge);
        return;
      }

      final bytes = selected.bytes;

      if (bytes == null || bytes.isEmpty) {
        _showMessage(l10n.creditKycFileUnavailable);
        return;
      }

      final document = KycDocumentFile(
        bytes: bytes,
        filename: selected.name,
      );

      setState(() {
        switch (type) {
          case 'aadhaar_front':
            _aadhaarFront = document;
            break;
          case 'aadhaar_back':
            _aadhaarBack = document;
            break;
          case 'pan_card':
            _panCard = document;
            break;
          case 'additional':
            _additional = document;
            break;
        }
      });
    } catch (_) {
      _showMessage(l10n.creditKycFileUnavailable);
    }
  }

  void _removeDocument(String type) {
    setState(() {
      switch (type) {
        case 'aadhaar_front':
          _aadhaarFront = null;
          break;
        case 'aadhaar_back':
          _aadhaarBack = null;
          break;
        case 'pan_card':
          _panCard = null;
          break;
        case 'additional':
          _additional = null;
          break;
      }
    });
  }

  bool _validateDocuments() {
    if (_aadhaarFront == null || _aadhaarBack == null || _panCard == null) {
      _showMessage(context.l10n.creditKycRequiredDocuments);
      return false;
    }

    if (!_consentAccepted) {
      _showMessage(context.l10n.creditKycConsentRequired);
      return false;
    }

    return true;
  }

  Future<void> _submitKyc() async {
    if (_isSubmitting) return;

    if (widget.vendorId <= 0) {
      _showMessage(context.l10n.creditKycVendorIdMissing);
      return;
    }

    if (!_formKey.currentState!.validate()) return;
    if (!_validateDocuments()) return;

    setState(() => _isSubmitting = true);

    try {
      final result = await _repository.submitKyc(
        vendorId: widget.vendorId,
        aadhaarFront: _aadhaarFront!,
        aadhaarBack: _aadhaarBack!,
        panCard: _panCard!,
        additional: _additional,
        aadhaarNumber: _aadhaarController.text.trim(),
        panNumber: _panController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        _submittedData = result;
      });
    } catch (_) {
      if (!mounted) return;

      _showMessage(context.l10n.creditKycSubmitFailed);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: AppBar(
        title: Text(
          l10n.creditKycTitle,
          style: RapidTextStyles.heading,
        ),
        backgroundColor: RapidColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: widget.vendorId <= 0
            ? _buildMissingVendor()
            : _submittedData != null
                ? _buildSuccess()
                : _buildForm(),
      ),
    );
  }

  Widget _buildMissingVendor() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          context.l10n.creditKycVendorIdMissing,
          textAlign: TextAlign.center,
          style: RapidTextStyles.body,
        ),
      ),
    );
  }

  Widget _buildForm() {
    final l10n = context.l10n;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          _buildIntroCard(),
          const SizedBox(height: 22),
          _sectionTitle(l10n.creditKycDetailsTitle),
          const SizedBox(height: 14),
          _buildInput(
            label: l10n.creditKycAadhaarNumber,
            hint: l10n.creditKycAadhaarHint,
            controller: _aadhaarController,
            maxLength: 12,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            validator: (value) {
              final number = value?.trim() ?? '';

              if (number.isEmpty) return null;

              if (!RegExp(r'^\d{12}$').hasMatch(number)) {
                return l10n.creditKycAadhaarInvalid;
              }

              return null;
            },
          ),
          const SizedBox(height: 14),
          _buildInput(
            label: l10n.creditKycPanNumber,
            hint: l10n.creditKycPanHint,
            controller: _panController,
            maxLength: 10,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                RegExp(r'[a-zA-Z0-9]'),
              ),
            ],
            validator: (value) {
              final number = value?.trim().toUpperCase() ?? '';

              if (number.isEmpty) return null;

              if (!RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(number)) {
                return l10n.creditKycPanInvalid;
              }

              return null;
            },
          ),
          const SizedBox(height: 26),
          _sectionTitle(l10n.creditKycDocumentsTitle),
          const SizedBox(height: 6),
          Text(
            l10n.creditKycFileRules,
            style: RapidTextStyles.caption.copyWith(
              color: RapidColors.inkMuted,
            ),
          ),
          const SizedBox(height: 16),
          _buildDocumentTile(
            title: l10n.creditKycAadhaarFront,
            file: _aadhaarFront,
            onPick: () => _pickDocument('aadhaar_front'),
            onRemove: () => _removeDocument('aadhaar_front'),
            requiredDocument: true,
          ),
          const SizedBox(height: 12),
          _buildDocumentTile(
            title: l10n.creditKycAadhaarBack,
            file: _aadhaarBack,
            onPick: () => _pickDocument('aadhaar_back'),
            onRemove: () => _removeDocument('aadhaar_back'),
            requiredDocument: true,
          ),
          const SizedBox(height: 12),
          _buildDocumentTile(
            title: l10n.creditKycPanCard,
            file: _panCard,
            onPick: () => _pickDocument('pan_card'),
            onRemove: () => _removeDocument('pan_card'),
            requiredDocument: true,
          ),
          const SizedBox(height: 12),
          _buildDocumentTile(
            title: l10n.creditKycAdditionalDocument,
            file: _additional,
            onPick: () => _pickDocument('additional'),
            onRemove: () => _removeDocument('additional'),
            requiredDocument: false,
          ),
          const SizedBox(height: 22),
          _buildConsent(),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submitKyc,
              style: ElevatedButton.styleFrom(
                backgroundColor: RapidColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    RapidColors.primary.withValues(alpha: 0.5),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.3,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      l10n.creditKycSubmit,
                      style: RapidTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntroCard() {
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: RapidColors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: RapidColors.primary.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: RapidColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.verified_user_outlined,
              color: RapidColors.primary,
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              l10n.creditKycSubtitle,
              style: RapidTextStyles.body.copyWith(
                color: RapidColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: RapidTextStyles.sectionTitle.copyWith(
        color: RapidColors.ink,
      ),
    );
  }

  Widget _buildInput({
    required String label,
    required String hint,
    required TextEditingController controller,
    int? maxLength,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: RapidTextStyles.captionBold.copyWith(
            color: RapidColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: RapidColors.surface2,
            counterText: '',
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
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentTile({
    required String title,
    required KycDocumentFile? file,
    required VoidCallback onPick,
    required VoidCallback onRemove,
    required bool requiredDocument,
  }) {
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RapidColors.border),
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color:
                  file != null ? RapidColors.successSoft : RapidColors.surface2,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              file != null
                  ? Icons.check_circle_outline
                  : Icons.upload_file_outlined,
              color: file != null ? RapidColors.success : RapidColors.inkMuted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: RapidTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: RapidColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  file?.filename ??
                      (requiredDocument
                          ? l10n.creditKycRequiredLabel
                          : l10n.creditKycOptional),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: RapidTextStyles.caption.copyWith(
                    color: file != null
                        ? RapidColors.success
                        : RapidColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (file != null)
            IconButton(
              tooltip: l10n.creditKycRemoveFile,
              onPressed: onRemove,
              icon: Icon(
                Icons.close,
                color: RapidColors.danger,
                size: 20,
              ),
            ),
          TextButton(
            onPressed: onPick,
            child: Text(
              file == null
                  ? l10n.creditKycChooseFile
                  : l10n.creditKycChangeFile,
              style: RapidTextStyles.captionBold.copyWith(
                color: RapidColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsent() {
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RapidColors.surface2,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: _consentAccepted,
            activeColor: RapidColors.primary,
            onChanged: (value) {
              setState(() {
                _consentAccepted = value ?? false;
              });
            },
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 11),
              child: Text(
                l10n.creditKycConsent,
                style: RapidTextStyles.body.copyWith(
                  color: RapidColors.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccess() {
    final l10n = context.l10n;
    final data = _submittedData!;
    final status = (data['overall_status'] ?? 'submitted').toString();

    final documents =
        data['documents'] is List ? data['documents'] as List : const [];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 24),
        Icon(
          Icons.check_circle_rounded,
          size: 76,
          color: RapidColors.success,
        ),
        const SizedBox(height: 18),
        Text(
          l10n.creditKycSubmittedTitle,
          textAlign: TextAlign.center,
          style: RapidTextStyles.sectionTitle,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.creditKycSubmittedBody,
          textAlign: TextAlign.center,
          style: RapidTextStyles.body.copyWith(
            color: RapidColors.inkMuted,
          ),
        ),
        const SizedBox(height: 26),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: RapidColors.successSoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: RapidColors.success.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.creditKycOverallStatus,
                style: RapidTextStyles.caption,
              ),
              const SizedBox(height: 6),
              Text(
                _statusLabel(status),
                style: RapidTextStyles.sectionTitle.copyWith(
                  color: RapidColors.success,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.creditKycDocumentsTitle,
          style: RapidTextStyles.sectionTitle,
        ),
        const SizedBox(height: 12),
        for (final item in documents)
          if (item is Map)
            _buildSubmittedDocument(
              Map<String, dynamic>.from(item),
            ),
        const SizedBox(height: 28),
        SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: () => Get.back(),
            style: ElevatedButton.styleFrom(
              backgroundColor: RapidColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(l10n.creditKycBack),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmittedDocument(Map<String, dynamic> document) {
    final type =
        (document['document_type'] ?? '').toString().replaceAll('_', ' ');

    final maskedNumber = document['document_number_masked']?.toString();

    final status = document['verification_status']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: RapidColors.border),
      ),
      child: Row(
        children: [
          Icon(
            Icons.description_outlined,
            color: RapidColors.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type,
                  style: RapidTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (maskedNumber != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    maskedNumber,
                    style: RapidTextStyles.caption,
                  ),
                ],
              ],
            ),
          ),
          Text(
            _statusLabel(status),
            style: RapidTextStyles.captionBold.copyWith(
              color: RapidColors.success,
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(String status) {
    final l10n = context.l10n;

    switch (status.toLowerCase()) {
      case 'submitted':
        return l10n.creditKycStatusSubmitted;
      case 'approved':
        return l10n.creditKycStatusApproved;
      case 'rejected':
        return l10n.creditKycStatusRejected;
      default:
        return status;
    }
  }
}
