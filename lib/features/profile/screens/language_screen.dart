import 'package:circle_flags/circle_flags.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/i18n/locale_controller.dart';
import '../../../core/navigation/app_nav.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  /// Languages to offer: every bundled [RapidLanguage] the operator has also
  /// enabled in `/api/bootstrap`'s `languages` list. Older backends (or one
  /// still rolling the field out) send no `languages` at all, in which case
  /// every bundled language is offered — same as before this field existed.
  /// If the intersection would be empty (e.g. a backend-only code the app
  /// doesn't bundle yet), fall back to the full bundled list too, so the
  /// picker never ends up with nothing to show.
  static List<RapidLanguage> _offeredLanguages() {
    final bootstrap = Get.isRegistered<AppConfigController>()
        ? Get.find<AppConfigController>().bootstrap
        : null;
    final enabled = bootstrap?.languages;
    if (enabled == null || enabled.isEmpty) return RapidLanguages.supported;
    final enabledCodes = enabled.map((e) => e.code).toSet();
    final filtered = RapidLanguages.supported
        .where((language) => enabledCodes.contains(language.code))
        .toList(growable: false);
    return filtered.isEmpty ? RapidLanguages.supported : filtered;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LocaleController>();
    final languages = _offeredLanguages();

    return Scaffold(
      backgroundColor: RapidColors.surface2,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _LanguageHeader(title: context.l10n.languageTitle),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
              child: Text(
                context.l10n.languageSubtitle,
                style: RapidTextStyles.caption.copyWith(fontSize: 13),
              ),
            ),
            Expanded(
              child: Obx(() {
                // Read the observable here, in the Obx closure itself —
                // itemBuilder runs during layout, outside the tracked scope.
                final selectedCode = controller.language.code;
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: languages.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final language = languages[index];
                    return _LanguageTile(
                      language: language,
                      selected: language.code == selectedCode,
                      onTap: () => _select(context, controller, language),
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

  Future<void> _select(
    BuildContext context,
    LocaleController controller,
    RapidLanguage language,
  ) async {
    if (language.code == controller.language.code) {
      AppNav.back();
      return;
    }
    await controller.setLanguage(language);
    // Read after the switch so the confirmation is already in the new language.
    final message = Get.context == null
        ? null
        : AppLocalizations.of(Get.context!).languageApplied;
    AppNav.back();
    if (message != null) {
      RapidToast.success(message);
    }
  }
}

class _LanguageHeader extends StatelessWidget {
  const _LanguageHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: Row(
        children: [
          GestureDetector(
            onTap: AppNav.back,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: RapidColors.surface2,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: PhosphorIcon(
                  isRtl
                      ? PhosphorIconsRegular.arrowRight
                      : PhosphorIconsRegular.arrowLeft,
                  size: 18,
                  color: RapidColors.ink,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(title, style: RapidTextStyles.heading.copyWith(fontSize: 18)),
        ],
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final RapidLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? RapidColors.accentSoft : RapidColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? RapidColors.primary : RapidColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            ClipOval(
              child: CircleFlag(language.countryCode, size: 34),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    language.nativeName,
                    // The name always reads in its own script's direction,
                    // regardless of the app's current direction.
                    textDirection: language.textDirection,
                    style: RapidTextStyles.bodyMedium.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    language.englishName,
                    style: RapidTextStyles.caption.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            if (selected)
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: RapidColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: PhosphorIcon(
                    PhosphorIconsBold.check,
                    size: 13,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
