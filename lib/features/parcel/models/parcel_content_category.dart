import 'package:flutter/widgets.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/i18n/l10n.dart';

enum ParcelContentCategory {
  documents(apiLabel: 'Documents', icon: PhosphorIconsFill.fileText),
  food(apiLabel: 'Food', icon: PhosphorIconsFill.hamburger),
  electronics(apiLabel: 'Electronics', icon: PhosphorIconsFill.deviceMobile),
  clothing(apiLabel: 'Clothing', icon: PhosphorIconsFill.tShirt),
  gifts(apiLabel: 'Gifts', icon: PhosphorIconsFill.gift),
  other(apiLabel: 'Other', icon: PhosphorIconsFill.dotsThreeCircle);

  const ParcelContentCategory({required this.apiLabel, required this.icon});

  /// English wording folded into the request's `contents` text for the
  /// courier and back office.
  final String apiLabel;
  final IconData icon;

  String label(AppLocalizations l10n) => switch (this) {
        documents => l10n.parcelCategoryDocuments,
        food => l10n.parcelCategoryFood,
        electronics => l10n.parcelCategoryElectronics,
        clothing => l10n.parcelCategoryClothing,
        gifts => l10n.parcelCategoryGifts,
        other => l10n.parcelCategoryOther,
      };
}
