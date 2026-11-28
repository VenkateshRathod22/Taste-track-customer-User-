import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_screens/rapidmart_screens.dart'
    show
        HeaderSearchData,
        HeaderSearchSection,
        HostListener,
        ResolvedSection,
        ScreenHost,
        ScreenThemeScope;
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/address_label.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../notifications/data/inbox_controller.dart';

/// The home screen's `header_search`: the package's own title/address and
/// search bar, plus the app chrome the section catalogue has no slot for —
/// Snap to Shop and the notifications bell with its unread badge.
///
/// Registered only for the `home` screen. Because it replaces the default
/// builder, ScreenView does not pin the home search bar even when the
/// section is `sticky` (the default home header isn't sticky).
class HomeScreenHeader extends StatelessWidget {
  const HomeScreenHeader(
      {super.key, required this.section, required this.host});

  final ResolvedSection section;
  final ScreenHost host;

  /// Light (white) chrome: from the campaign skin when it colours the
  /// header (P2.4), else from the section's own background.
  bool _onColor(BuildContext context) {
    final skin = ScreenThemeScope.maybeOf(context);
    if (skin != null &&
        (skin.headerBackground != null || skin.headerForeground != null)) {
      return skin.lightChromeOn(skin.headerBackground?.color ??
          section.appearance.background?.color ??
          RapidColors.surface);
    }
    final bg = section.appearance.background;
    if (bg == null) return false;
    if (bg.isToken && bg.token != 'primary' && bg.token != 'ink') return false;
    return ThemeData.estimateBrightnessForColor(bg.color) == Brightness.dark;
  }

  @override
  Widget build(BuildContext context) {
    final onColor = _onColor(context);
    // No greeting headline: the address, search and live order move up.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: _AddressButton(
                  host: host,
                  onColor: onColor,
                  etaLabel: section.dataAs<HeaderSearchData>()?.etaLabel,
                ),
              ),
              const SizedBox(width: 12),
              _Bell(onColor: onColor),
            ],
          ),
        ),
        // The package's search field, with Snap to Shop inside its end.
        Stack(
          children: [
            HeaderSearchSection.bar(section, host, filled: true),
            PositionedDirectional(
              end: 20,
              top: 8,
              height: 46,
              child: _SnapButton(),
            ),
          ],
        ),
      ],
    );
  }
}

/// "DELIVERY IN 15 MIN" (the grocery promise; "DELIVER TO" without one)
/// over the address on one line with ▾.
class _AddressButton extends StatelessWidget {
  const _AddressButton(
      {required this.host, required this.onColor, this.etaLabel});

  final ScreenHost host;
  final bool onColor;
  final String? etaLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = onColor ? Colors.white : RapidColors.ink;
    final muted =
        onColor ? Colors.white.withValues(alpha: 0.8) : RapidColors.inkMuted;
    final eyebrow = etaLabel != null
        ? l10n.groceryDeliveryIn(etaLabel!)
        : l10n.homeDeliverTo;
    return HostListener(
      host: host,
      builder: (context) {
        final label = host.deliveryAddressLabel();
        // A saved address leads with its name: "Home · Marina Walk, …".
        final name = Get.isRegistered<SessionStore>()
            ? Get.find<SessionStore>().deliveryAddressName
            : null;
        final address = label == null
            ? host.strings.chooseAddress
            : name != null
                ? '${addressLabelDisplay(l10n, name)} · ${withoutPlusCode(label)}'
                : withoutPlusCode(label);
        return Semantics(
          button: true,
          label: '$eyebrow, ${label ?? address}',
          child: ExcludeSemantics(
            child: InkWell(
              onTap: host.onAddressTap,
              borderRadius: BorderRadius.circular(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    eyebrow.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: RapidTextStyles.micro.copyWith(
                      fontSize: 11,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: onColor ? Colors.white : RapidColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: RapidTextStyles.bodyMedium
                              .weight(FontWeight.w800)
                              .copyWith(fontSize: 16, height: 1.25, color: ink),
                        ),
                      ),
                      const SizedBox(width: 6),
                      PhosphorIcon(PhosphorIconsBold.caretDown,
                          size: 13, color: muted),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Snap to Shop, inside the search field's end — only when the server can
/// serve it (an AI key is set).
class _SnapButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AppConfigController>()) {
      return const SizedBox.shrink();
    }
    final config = Get.find<AppConfigController>();
    return Obx(
        () => config.snapToShop ? _button(context) : const SizedBox.shrink());
  }

  Widget _button(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: context.l10n.homeSnapToShop,
          child: InkWell(
            onTap: AppNav.toSnap,
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 42,
              height: 46,
              child: Center(
                child: PhosphorIcon(PhosphorIconsRegular.camera,
                    size: 19, color: RapidColors.ink),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The notifications bell with its unread badge.
class _Bell extends StatelessWidget {
  const _Bell({required this.onColor});

  final bool onColor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = onColor ? Colors.white : RapidColors.ink;

    Widget circle(IconData icon) => Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: onColor
                ? Colors.white.withValues(alpha: 0.18)
                : RapidColors.surface2,
            shape: BoxShape.circle,
          ),
          child: Center(child: PhosphorIcon(icon, size: 19, color: ink)),
        );

    return Semantics(
      button: true,
      label: l10n.homeNotifications,
      child: GestureDetector(
        onTap: AppNav.toNotifications,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            circle(PhosphorIconsRegular.bell),
            if (Get.isRegistered<InboxController>())
              Obx(() {
                final unread =
                    Get.find<InboxController>().unreadNotifications.value;
                if (unread == 0) return const SizedBox.shrink();
                return PositionedDirectional(
                  top: -2,
                  end: -2,
                  child: Container(
                    constraints:
                        const BoxConstraints(minWidth: 17, minHeight: 17),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: RapidColors.accent,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: RapidColors.surface, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      unread > 9 ? '9+' : '$unread',
                      style: RapidTextStyles.micro.copyWith(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: RapidColors.onAccent,
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
