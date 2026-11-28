import 'package:flutter/material.dart';

import 'address_picker_sheet.dart';
import 'home_catalog_empty_state.dart';

/// "Set your delivery location" for screens whose results depend on the
/// delivery zone (search, store list, grocery aisle, promotions) when no
/// zone is known yet — instead of an empty "no products" state.
class SetLocationPrompt extends StatelessWidget {
  const SetLocationPrompt({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomeCatalogEmptyState(
      kind: HomeCatalogEmptyKind.noLocation,
      onChangeLocation: AddressPickerSheet.show,
    );
  }
}
