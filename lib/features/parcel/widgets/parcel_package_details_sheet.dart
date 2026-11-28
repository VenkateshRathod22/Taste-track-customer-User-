import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../controllers/parcel_controller.dart';
import '../models/parcel_content_category.dart';
import '../models/parcel_weight_bracket.dart';
import '../../../core/money/money.dart';

/// "Package details" bottom sheet — opened when the parcel screen's
/// Contents row is tapped. Category, description, weight, declared value,
/// fragile handling, and an optional photo.
class ParcelPackageDetailsSheet extends StatefulWidget {
  const ParcelPackageDetailsSheet({required this.controller, super.key});

  final ParcelController controller;

  static Future<void> show() {
    return Get.bottomSheet(
      ParcelPackageDetailsSheet(controller: Get.find<ParcelController>()),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  State<ParcelPackageDetailsSheet> createState() =>
      _ParcelPackageDetailsSheetState();
}

class _ParcelPackageDetailsSheetState extends State<ParcelPackageDetailsSheet> {
  late final TextEditingController _descriptionController;
  late final TextEditingController _valueController;
  final _picker = ImagePicker();

  ParcelController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _descriptionController =
        TextEditingController(text: controller.contentDescription.value ?? '');
    final value = controller.declaredValue.value;
    _valueController = TextEditingController(
      // Plain number for editing — no symbol or grouping.
      text: value == null
          ? ''
          : (value == value.roundToDouble()
              ? value.toStringAsFixed(0)
              : value.toString()),
    );
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await _picker.pickImage(
        source: ImageSource.gallery, maxWidth: 1024, imageQuality: 85);
    if (file == null) return;
    final Uint8List bytes = await file.readAsBytes();
    controller.setPhoto(bytes);
  }

  void _save() {
    controller.setContentDescription(_descriptionController.text);
    final raw = _valueController.text.trim().replaceAll(',', '.');
    final value = double.tryParse(raw);
    // Matches the API's 0–100000 range; anything else is dropped.
    controller.setDeclaredValue(
        value != null && value >= 0 && value <= 100000 ? value : null);
    controller.savePackageDetails();
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final l10n = context.l10n;

    return Container(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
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
                  borderRadius: BorderRadius.circular(999)),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 12, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(l10n.parcelPackageDetails,
                        style: RapidTextStyles.heading.copyWith(fontSize: 20)),
                  ),
                  RapidIconButton(
                      subtle: true,
                      icon: const PhosphorIcon(PhosphorIconsRegular.x),
                      onTap: Get.back),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.parcelWhatSending,
                        style: RapidTextStyles.sectionTitle
                            .copyWith(fontSize: 15)),
                    const SizedBox(height: 12),
                    _buildCategoryGrid(),
                    const SizedBox(height: 20),
                    _sectionLabel(l10n.parcelDescribeContents,
                        badge: l10n.commonOptional),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _descriptionController,
                      maxLines: 2,
                      maxLength: 160,
                      decoration: InputDecoration(
                        hintText: l10n.parcelDescribeHint,
                        hintStyle: RapidTextStyles.body.copyWith(
                            color: RapidColors.inkMuted, fontSize: 13),
                        contentPadding: const EdgeInsets.all(14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: RapidColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: RapidColors.border),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(l10n.parcelApproxWeight,
                        style: RapidTextStyles.sectionTitle
                            .copyWith(fontSize: 15)),
                    const SizedBox(height: 10),
                    _buildWeightChips(),
                    const SizedBox(height: 20),
                    _sectionLabel(l10n.parcelDeclaredValue,
                        badge: l10n.commonOptional),
                    const SizedBox(height: 10),
                    _buildDeclaredValueField(),
                    const SizedBox(height: 20),
                    Text(l10n.parcelHandling,
                        style: RapidTextStyles.sectionTitle
                            .copyWith(fontSize: 15)),
                    const SizedBox(height: 10),
                    _buildFragileToggle(),
                    const SizedBox(height: 20),
                    _sectionLabel(l10n.parcelAddPhoto,
                        badge: l10n.commonOptional),
                    const SizedBox(height: 10),
                    _buildPhotoPicker(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Obx(
                () => RapidButton(
                  label: l10n.parcelSaveDetails,
                  variant: RapidButtonVariant.primary,
                  icon: const PhosphorIcon(PhosphorIconsFill.checkCircle,
                      size: 18),
                  onPressed:
                      controller.contentCategory.value != null ? _save : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String title, {required String badge}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(title,
              style: RapidTextStyles.sectionTitle.copyWith(fontSize: 15)),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
              color: RapidColors.surface2,
              borderRadius: BorderRadius.circular(6)),
          child: Text(badge,
              style: RapidTextStyles.micro
                  .copyWith(fontSize: 10.5, color: RapidColors.inkMuted)),
        ),
      ],
    );
  }

  Widget _buildCategoryGrid() {
    return Obx(() {
      final selected = controller.contentCategory.value;
      return GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.05,
        children: ParcelContentCategory.values.map((category) {
          final isSelected = selected == category;
          return GestureDetector(
            onTap: () => controller.setContentCategory(category),
            child: Container(
              decoration: BoxDecoration(
                color:
                    isSelected ? RapidColors.accentSoft : RapidColors.surface,
                borderRadius: RapidRadius.brLg,
                border: Border.all(
                    color:
                        isSelected ? RapidColors.primary : RapidColors.border,
                    width: isSelected ? 1.5 : 1),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: RapidColors.surface2,
                        borderRadius: RapidRadius.brMd),
                    child: Center(
                      child: PhosphorIcon(category.icon,
                          size: 19, color: RapidColors.ink),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    category.label(context.l10n),
                    style: RapidTextStyles.captionBold
                        .copyWith(fontSize: 12.5, color: RapidColors.ink),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _buildWeightChips() {
    return Obx(() {
      final selected = controller.weightBracket.value;
      return Row(
        children: ParcelWeightBracket.values.map((bracket) {
          final isSelected = selected == bracket;
          return Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                  end: bracket == ParcelWeightBracket.values.last ? 0 : 8),
              child: GestureDetector(
                onTap: () => controller.setWeightBracket(bracket),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? RapidColors.accentSoft
                        : RapidColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                        color: isSelected
                            ? RapidColors.primary
                            : RapidColors.border,
                        width: isSelected ? 1.5 : 1),
                  ),
                  child: Text(
                    bracket.label(context.l10n),
                    style: RapidTextStyles.captionBold.copyWith(
                      fontSize: 12.5,
                      color: isSelected ? RapidColors.primary : RapidColors.ink,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _buildDeclaredValueField() {
    final suffix = Get.isRegistered<AppConfigController>() &&
        Get.find<AppConfigController>().market.symbolSuffix;
    final symbol = Text(Money.symbol,
        style: RapidTextStyles.bodyMedium.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: RapidColors.inkMuted));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        border: Border.all(color: RapidColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          // Symbol on the side the market writes it (prefix or suffix).
          if (!suffix) ...[symbol, const SizedBox(width: 8)],
          Expanded(
            child: TextField(
              controller: _valueController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: RapidTextStyles.bodyMedium
                  .copyWith(fontSize: 16, fontWeight: FontWeight.w700),
              decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 14)),
            ),
          ),
          if (suffix) ...[const SizedBox(width: 8), symbol],
        ],
      ),
    );
  }

  Widget _buildFragileToggle() {
    return Obx(() {
      final isFragile = controller.fragile.value;
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: RapidColors.border),
          borderRadius: RapidRadius.brLg,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: RapidColors.dangerSoft,
                  borderRadius: RapidRadius.brMd),
              child: Center(
                child: PhosphorIcon(PhosphorIconsFill.warning,
                    size: 19, color: RapidColors.danger),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.parcelFragileTitle,
                      style: RapidTextStyles.bodyMedium.copyWith(
                          fontSize: 13.5, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.parcelFragileBody,
                    style: RapidTextStyles.caption
                        .copyWith(fontSize: 11.5, height: 1.3),
                  ),
                ],
              ),
            ),
            Switch(
              value: isFragile,
              activeThumbColor: Colors.white,
              activeTrackColor: RapidColors.primary,
              onChanged: (_) => controller.toggleFragile(),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildPhotoPicker() {
    return Obx(() {
      final bytes = controller.photoBytes.value;

      return GestureDetector(
        onTap: _pickPhoto,
        child: Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: RapidColors.surface2,
            borderRadius: RapidRadius.brLg,
            border:
                Border.all(color: RapidColors.border, style: BorderStyle.solid),
          ),
          clipBehavior: Clip.antiAlias,
          child: bytes != null
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(bytes, fit: BoxFit.cover),
                    PositionedDirectional(
                      top: 4,
                      end: 4,
                      child: GestureDetector(
                        onTap: controller.clearPhoto,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                              color: Colors.black54, shape: BoxShape.circle),
                          child: const Center(
                            child: PhosphorIcon(PhosphorIconsBold.x,
                                size: 12, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    PhosphorIcon(PhosphorIconsRegular.camera,
                        size: 20, color: RapidColors.inkMuted),
                    const SizedBox(height: 6),
                    Text(context.l10n.commonAdd,
                        style: RapidTextStyles.caption.copyWith(
                            fontSize: 11.5, color: RapidColors.inkMuted)),
                  ],
                ),
        ),
      );
    });
  }
}
