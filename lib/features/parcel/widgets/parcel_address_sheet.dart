import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/location/models/place_models.dart';
import '../../../core/location/places_repository.dart';

/// Minimal address search sheet for picking a parcel pickup or drop-off
/// point — search only, no saved addresses or zone side effects (unlike the
/// delivery-location picker).
class ParcelAddressSheet extends StatefulWidget {
  const ParcelAddressSheet({super.key, required this.title});

  final String title;

  static Future<ResolvedPlace?> show({required String title}) {
    return Get.bottomSheet<ResolvedPlace>(
      ParcelAddressSheet(title: title),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  State<ParcelAddressSheet> createState() => _ParcelAddressSheetState();
}

class _ParcelAddressSheetState extends State<ParcelAddressSheet> {
  final _searchController = TextEditingController();
  final _results = <PlacePrediction>[].obs;
  final _isSearching = false.obs;
  final _isResolving = false.obs;
  Timer? _debounce;

  PlacesRepository get _places => Get.find<PlacesRepository>();

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    if (value.trim().length < 2) {
      _results.clear();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(value));
  }

  final _failed = false.obs;

  Future<void> _search(String query) async {
    _isSearching.value = true;
    _failed.value = false;
    try {
      _results.value = await _places.autocomplete(query);
    } catch (_) {
      _results.clear();
      _failed.value = true;
    } finally {
      _isSearching.value = false;
    }
  }

  Future<void> _select(PlacePrediction prediction) async {
    _isResolving.value = true;
    try {
      final place = await _places.placeDetails(prediction.placeId);
      if (mounted) Navigator.of(context).pop(place);
    } catch (_) {
      _isResolving.value = false;
      _failed.value = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.82),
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(widget.title,
                    style: RapidTextStyles.heading.copyWith(fontSize: 20)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: RapidColors.surface2,
                  borderRadius: RapidRadius.brMd,
                ),
                child: Row(
                  children: [
                    PhosphorIcon(PhosphorIconsRegular.magnifyingGlass,
                        size: 18, color: RapidColors.inkMuted),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        onChanged: _onChanged,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: context.l10n.locationSetupSearchHint,
                          hintStyle: RapidTextStyles.body
                              .copyWith(color: RapidColors.inkMuted),
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 13),
                        ),
                        style: RapidTextStyles.body,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: Obx(() {
                if (_isSearching.value || _isResolving.value) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  );
                }
                if (_results.isEmpty) {
                  if (_failed.value) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      child: Text(
                        context.l10n.parcelAddressSearchFailed,
                        style: RapidTextStyles.caption
                            .copyWith(color: RapidColors.danger),
                      ),
                    );
                  }
                  return const SizedBox(height: 24);
                }
                return ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                  itemCount: _results.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, color: RapidColors.border),
                  itemBuilder: (context, index) {
                    final prediction = _results[index];
                    return ListTile(
                      onTap: () => _select(prediction),
                      leading: PhosphorIcon(PhosphorIconsRegular.mapPin,
                          size: 20, color: RapidColors.inkMuted),
                      title: Text(
                        prediction.mainText,
                        style:
                            RapidTextStyles.bodyMedium.copyWith(fontSize: 14),
                      ),
                      subtitle: prediction.secondaryText != null
                          ? Text(
                              prediction.secondaryText!,
                              style: RapidTextStyles.caption
                                  .copyWith(fontSize: 12.5),
                            )
                          : null,
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
