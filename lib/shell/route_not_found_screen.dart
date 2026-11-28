import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../core/i18n/l10n.dart';
import '../core/navigation/app_nav.dart';

/// GetMaterialApp's `unknownRoute`: a stale deep link or push target lands
/// here instead of on a blank red error page.
class RouteNotFoundScreen extends StatelessWidget {
  const RouteNotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PhosphorIcon(PhosphorIconsRegular.compass,
                    size: 48, color: RapidColors.inkMuted),
                const SizedBox(height: 14),
                Text(l10n.screenNotFoundTitle,
                    textAlign: TextAlign.center,
                    style: RapidTextStyles.heading),
                const SizedBox(height: 6),
                Text(l10n.routeNotFoundBody,
                    textAlign: TextAlign.center,
                    style: RapidTextStyles.body
                        .copyWith(color: RapidColors.inkMuted)),
                const SizedBox(height: 18),
                RapidButton(
                  label: l10n.routeNotFoundHome,
                  expand: false,
                  onPressed: AppNav.toHome,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
