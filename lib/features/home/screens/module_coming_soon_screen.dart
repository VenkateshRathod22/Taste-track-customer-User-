import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../widgets/module_back_bar.dart';

/// Args for [ModuleComingSoonScreen] — one reusable placeholder for any
/// module the bootstrap doesn't list as live yet (see `HomeModuleGrid`).
class ModuleComingSoonArgs {
  const ModuleComingSoonArgs({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;
}

class ModuleComingSoonScreen extends StatelessWidget {
  const ModuleComingSoonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as ModuleComingSoonArgs?;
    final l10n = context.l10n;
    final title = args?.title ?? l10n.homeComingSoon;
    final subtitle = args?.subtitle ?? l10n.homeModuleComingSoonBody;
    final icon = args?.icon ?? PhosphorIconsRegular.sparkle;

    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            ModuleBackBar(title: title),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: RapidColors.accentSoft,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: PhosphorIcon(icon,
                              size: 32, color: RapidColors.primary),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.homeModuleOnTheWay(title),
                        textAlign: TextAlign.center,
                        style: RapidTextStyles.heading.copyWith(fontSize: 20),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: RapidTextStyles.body.copyWith(
                          fontSize: 14.5,
                          color: RapidColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
