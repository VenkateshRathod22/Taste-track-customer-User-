import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/network/api_exception.dart';
import '../data/support_repository.dart';
import '../models/support_ticket.dart';
import '../../home/widgets/module_back_bar.dart';

/// Opens a support ticket: what it's about (categories from the server),
/// the message, up to [maxPhotos] photos (private upload), and — when opened
/// from an order or a parcel — that link. Pops with the created ticket.
class NewTicketScreen extends StatefulWidget {
  const NewTicketScreen({
    super.key,
    this.repository,
    this.orderId,
    this.orderNumber,
    this.parcelId,
    this.parcelNumber,
    this.category,
  });

  final SupportRepository? repository;
  final int? orderId;
  final String? orderNumber;
  final int? parcelId;
  final String? parcelNumber;

  /// Preselected category key (`order`, `parcel`…), when it exists.
  final String? category;

  static const maxPhotos = 4;

  @override
  State<NewTicketScreen> createState() => _NewTicketScreenState();
}

class _NewTicketScreenState extends State<NewTicketScreen> {
  late final SupportRepository _repo = widget.repository ?? SupportRepository();
  final _message = TextEditingController();
  final _picker = ImagePicker();
  final _photos = <Uint8List>[];
  List<SupportCategory> _categories = const [];
  String? _category;
  bool _loadingCategories = true;
  bool _categoriesFailed = false;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _loadingCategories = true;
      _categoriesFailed = false;
    });
    try {
      final categories = await _repo.categories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        final wanted = widget.category ??
            (widget.orderId != null
                ? 'order'
                : widget.parcelId != null
                    ? 'parcel'
                    : null);
        _category = categories.any((c) => c.key == wanted) ? wanted : null;
      });
    } catch (_) {
      if (mounted) setState(() => _categoriesFailed = true);
    } finally {
      if (mounted) setState(() => _loadingCategories = false);
    }
  }

  Future<void> _addPhoto() async {
    final l10n = context.l10n;
    if (_photos.length >= NewTicketScreen.maxPhotos) {
      setState(() => _error = l10n.supportMaxPhotos(NewTicketScreen.maxPhotos));
      return;
    }
    final file = await _picker.pickImage(
        source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (mounted) setState(() => _photos.add(bytes));
  }

  Future<void> _send() async {
    final l10n = context.l10n;
    final text = _message.text.trim();
    if (_category == null) {
      setState(() => _error = l10n.supportChooseCategory);
      return;
    }
    if (text.length < 3) {
      setState(() => _error = l10n.supportMessageTooShort);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final paths = <String>[];
      for (final photo in _photos) {
        try {
          paths.add(await _repo.uploadPhoto(photo));
        } catch (_) {
          if (mounted) setState(() => _error = l10n.supportPhotoFailed);
          return;
        }
      }
      final ticket = await _repo.open(
        category: _category!,
        message: text,
        orderId: widget.orderId,
        parcelId: widget.parcelId,
        attachments: paths,
      );
      if (!mounted) return;
      Get.back(result: ticket);
    } on ApiException catch (e) {
      final field = e.fieldErrors?.values.firstOrNull?.firstOrNull;
      if (mounted) {
        setState(() => _error = field ??
            (e.message.isNotEmpty ? e.message : l10n.supportSendFailed));
      }
    } catch (_) {
      if (mounted) setState(() => _error = l10n.supportSendFailed);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final about = widget.orderNumber != null
        ? l10n.supportAboutOrder(widget.orderNumber!)
        : widget.parcelNumber != null
            ? l10n.supportAboutParcel(widget.parcelNumber!)
            : null;

    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: PageBar(title: l10n.supportNewTitle),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (about != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: RapidColors.accentSoft,
                    borderRadius: RapidRadius.brLg),
                child: Row(
                  children: [
                    PhosphorIcon(PhosphorIconsRegular.package,
                        size: 20, color: RapidColors.ink),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(about, style: RapidTextStyles.bodyMedium)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(l10n.supportWhatAbout, style: RapidTextStyles.sectionTitle),
            const SizedBox(height: 10),
            if (_loadingCategories)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else if (_categoriesFailed)
              LoadErrorInline(onRetry: _loadCategories)
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in _categories)
                    ChoiceChip(
                      label: Text(category.label),
                      selected: _category == category.key,
                      onSelected: (_) => setState(() {
                        _category = category.key;
                        _error = null;
                      }),
                      selectedColor: RapidColors.accentSoft,
                      labelStyle: RapidTextStyles.bodyMedium,
                      side: BorderSide(
                          color: _category == category.key
                              ? RapidColors.primary
                              : RapidColors.border),
                    ),
                ],
              ),
            const SizedBox(height: 20),
            Text(l10n.supportMessageLabel, style: RapidTextStyles.sectionTitle),
            const SizedBox(height: 10),
            TextField(
              controller: _message,
              minLines: 5,
              maxLines: 10,
              maxLength: 4000,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.supportMessageHint,
                border:
                    const OutlineInputBorder(borderRadius: RapidRadius.brLg),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _photos.length; i++)
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: RapidRadius.brMd,
                        child: Image.memory(_photos[i],
                            width: 76, height: 76, fit: BoxFit.cover),
                      ),
                      PositionedDirectional(
                        top: 2,
                        end: 2,
                        child: Semantics(
                          button: true,
                          label: l10n.supportRemovePhoto,
                          child: GestureDetector(
                            onTap: () => setState(() => _photos.removeAt(i)),
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle),
                              child: const Icon(Icons.close,
                                  size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                if (_photos.length < NewTicketScreen.maxPhotos)
                  OutlinedButton.icon(
                    onPressed: _sending ? null : _addPhoto,
                    icon: const PhosphorIcon(PhosphorIconsRegular.camera,
                        size: 18),
                    label: Text(l10n.supportAddPhoto),
                  ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!,
                  style: RapidTextStyles.caption
                      .copyWith(color: RapidColors.danger)),
            ],
            const SizedBox(height: 20),
            RapidButton(
              label: l10n.supportSendRequest,
              icon: const PhosphorIcon(PhosphorIconsFill.paperPlaneRight,
                  size: 18),
              loading: _sending,
              onPressed: _sending ? null : _send,
            ),
          ],
        ),
      ),
    );
  }
}
