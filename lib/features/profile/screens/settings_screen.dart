import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/auth/logout_action.dart';
import '../../../core/config/legal_links.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/i18n/locale_controller.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/routes/app_routes.dart';
import '../controllers/settings_controller.dart';
import '../../home/widgets/module_back_bar.dart';

class SettingsScreen extends GetView<SettingsController> {
  const SettingsScreen({super.key});

  static final _sectionLabel = RapidTextStyles.micro.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.72,
  );

  LocaleController get locale => Get.find<LocaleController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            _buildHeader(context),
            _buildSectionLabel(context.l10n.settingsSectionNotifications),
            _SettingsGroup(
              children: [
                Obx(() {
                  // Blocked in the system settings: the switch can't help,
                  // so it shows off and the row leads to the system page.
                  final blocked = controller.osBlocked.value;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: blocked ? controller.openSystemSettings : null,
                    child: _SettingsToggleRow(
                      icon: PhosphorIconsRegular.bell,
                      label: context.l10n.settingsPushNotifications,
                      subtitle: blocked
                          ? context.l10n.settingsPushBlockedBySystem
                          : context.l10n.settingsPushNotificationsSubtitle,
                      value: controller.push.value && !blocked,
                      onChanged: blocked
                          ? (_) => controller.openSystemSettings()
                          : controller.setPush,
                    ),
                  );
                }),
                Obx(
                  () => _SettingsToggleRow(
                    icon: PhosphorIconsRegular.megaphone,
                    label: context.l10n.settingsPromotions,
                    value: controller.promo.value,
                    onChanged: controller.setPromo,
                  ),
                ),
              ],
            ),
            _buildSectionLabel(context.l10n.settingsSectionPreferences),
            _SettingsGroup(
              children: [
                Obx(
                  () => _SettingsLinkRow(
                    icon: PhosphorIconsRegular.translate,
                    label: context.l10n.settingsLanguage,
                    trailing: locale.language.nativeName,
                    onTap: () => AppNav.toNamed(AppRoutes.profileLanguage),
                  ),
                ),
                Obx(
                  () => _SettingsLinkRow(
                    icon: PhosphorIconsRegular.textAa,
                    label: context.l10n.settingsRtlLayout,
                    // Direction follows the chosen language rather than being
                    // separately switchable, so this row reports, not toggles.
                    badge: locale.isFollowingDevice
                        ? context.l10n.settingsRtlAuto
                        : (locale.isRtl
                            ? context.l10n.settingsRtlOn
                            : context.l10n.settingsRtlOff),
                    onTap: () => AppNav.toNamed(AppRoutes.profileLanguage),
                  ),
                ),
                Obx(
                  () => _SettingsToggleRow(
                    icon: PhosphorIconsRegular.moon,
                    label: context.l10n.settingsDarkMode,
                    value: controller.dark.value,
                    onChanged: controller.setDarkMode,
                  ),
                ),
              ],
            ),
            _buildSectionLabel(context.l10n.settingsSectionAccount),
            _SettingsGroup(
              children: [
                _SettingsLinkRow(
                  icon: PhosphorIconsRegular.key,
                  label: context.l10n.settingsSignInMethods,
                  onTap: () => AppNav.toNamed(AppRoutes.signInMethods),
                ),
                _SettingsLinkRow(
                  icon: PhosphorIconsRegular.userMinus,
                  label: context.l10n.settingsDeleteAccount,
                  danger: true,
                  onTap: () => AppNav.toNamed(AppRoutes.accountDeletion),
                ),
              ],
            ),
            _buildSectionLabel(context.l10n.settingsSectionSupport),
            _SettingsGroup(
              children: [
                _SettingsLinkRow(
                  icon: PhosphorIconsRegular.question,
                  label: context.l10n.settingsHelpCenter,
                  onTap: () => AppNav.toNamed(AppRoutes.profileHelp),
                ),
                // Help center already carries the contact options, so there is
                // no separate "Contact support" row pointing at the same screen.
                _SettingsLinkRow(
                  icon: PhosphorIconsRegular.fileText,
                  label: context.l10n.settingsTermsPrivacy,
                  onTap: () => LegalLinks.showSheet(context),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: RapidButton(
                label: context.l10n.settingsLogOut,
                variant: RapidButtonVariant.danger,
                onPressed: () => confirmAndLogout(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return ModuleBackBar(
      title: context.l10n.settingsTitle,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      child: Text(label.toUpperCase(), style: _sectionLabel),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RapidColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(height: 1, thickness: 1, color: RapidColors.border),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _SettingsToggleRow extends StatelessWidget {
  const _SettingsToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: RapidColors.surface2,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
                child: PhosphorIcon(icon, size: 17, color: RapidColors.ink)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: RapidTextStyles.bodyMedium.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 1),
                  Text(subtitle!,
                      style: RapidTextStyles.caption.copyWith(fontSize: 12)),
                ],
              ],
            ),
          ),
          RapidToggle(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _SettingsLinkRow extends StatelessWidget {
  const _SettingsLinkRow({
    required this.icon,
    required this.label,
    this.trailing,
    this.badge,
    this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final String? trailing;
  final String? badge;
  final VoidCallback? onTap;

  /// Red, like Profile's Log out: for a row that leads somewhere you can't
  /// easily undo (Delete account).
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? RapidColors.danger : RapidColors.ink;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: danger ? RapidColors.dangerSoft : RapidColors.surface2,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(child: PhosphorIcon(icon, size: 17, color: color)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: RapidTextStyles.bodyMedium
                    .weight(FontWeight.w600)
                    .copyWith(fontSize: 14, color: color),
              ),
            ),
            if (trailing != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: Text(trailing!,
                    style: RapidTextStyles.caption.copyWith(fontSize: 12)),
              ),
            if (badge != null)
              Container(
                margin: const EdgeInsetsDirectional.only(end: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: RapidColors.surface2,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge!,
                  style: RapidTextStyles.captionBold.copyWith(fontSize: 11),
                ),
              ),
            PhosphorIcon(
              context.forwardCaret,
              size: 14,
              color: RapidColors.inkMuted,
            ),
          ],
        ),
      ),
    );
  }
}
