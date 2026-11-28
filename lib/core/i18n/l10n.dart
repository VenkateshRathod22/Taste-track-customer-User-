import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/generated/app_localizations_en.dart';

export '../../l10n/generated/app_localizations.dart';

/// `context.l10n.someKey` — the accessor every widget should use.
extension L10nContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  bool get isRtl => Directionality.of(this) == TextDirection.rtl;

  /// Back arrow that points the right way in Arabic.
  IconData get backArrow =>
      isRtl ? PhosphorIconsRegular.arrowRight : PhosphorIconsRegular.arrowLeft;

  /// Forward arrow / row chevron, mirrored in right-to-left.
  IconData get forwardArrow =>
      isRtl ? PhosphorIconsRegular.arrowLeft : PhosphorIconsRegular.arrowRight;
  IconData get forwardCaret =>
      isRtl ? PhosphorIconsRegular.caretLeft : PhosphorIconsRegular.caretRight;
}

/// Escape hatch for controllers, repositories and snackbars that build user
/// text without a BuildContext in hand.
///
/// Prefer [L10nContextX.l10n] inside widgets — this leans on GetX's overlay
/// context and returns English if it is called before the first frame.
AppLocalizations get l10n {
  final context = Get.context;
  if (context == null) return AppLocalizationsEn();
  return AppLocalizations.of(context);
}
