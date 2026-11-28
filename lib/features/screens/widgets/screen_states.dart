import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_screens/rapidmart_screens.dart'
    show ResolvedSection, SectionLogging, SectionSkeleton, SectionTypes;
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';

/// Centered message card for a ScreenPage / See-all state (error, empty,
/// not found): icon, title, body and up to two actions.
class ScreenMessageCard extends StatelessWidget {
  const ScreenMessageCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actions = const [],
  });

  final IconData icon;
  final String title;
  final String body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
        decoration: BoxDecoration(
          color: RapidColors.surface2,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: RapidColors.accentSoft,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: PhosphorIcon(icon, size: 28, color: RapidColors.primary),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: RapidTextStyles.heading.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: RapidTextStyles.body.copyWith(
                fontSize: 14.5,
                height: 1.45,
                color: RapidColors.inkMuted,
              ),
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  // Long labels / large text shrink rather than overflow.
                  for (final action in actions)
                    FittedBox(fit: BoxFit.scaleDown, child: action),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Section-shaped shimmer blocks shown while a screen has nothing to render
/// yet (no cache, no bundled default) or below a bundled skeleton.
class ScreenLoadingSkeleton extends StatelessWidget {
  const ScreenLoadingSkeleton({super.key, this.includeHeader = false});

  final bool includeHeader;

  static ResolvedSection _stub(String type, String variant) => ResolvedSection(
        id: 'skeleton_$type$variant',
        type: type,
        variant: variant,
        lazy: true,
        logging: const SectionLogging(screen: '', version: 0, section: ''),
      );

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.commonLoading;
    final shapes = [
      if (includeHeader) _stub(SectionTypes.headerSearch, 'module'),
      _stub(SectionTypes.heroCarousel, 'card'),
      _stub(SectionTypes.categoryGrid, 'row'),
      _stub(SectionTypes.productRail, 'rail'),
      _stub(SectionTypes.storeRail, 'card'),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final shape in shapes)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SectionSkeleton(section: shape, semanticLabel: label),
          ),
      ],
    );
  }
}
