import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n/l10n.dart';
import 'api_config.dart';

/// The operator's public legal pages (terms, privacy, refunds, cookies), served by the same
/// backend as the API at `/{slug}` — see `routes/web.php` and
/// `config/legal.php` there for the slugs.
abstract final class LegalLinks {
  static const terms = 'terms';
  static const privacy = 'privacy';
  static const refunds = 'refunds';
  static const cookies = 'cookies';

  /// The public site shares the API's origin; any path prefix on the API base
  /// (e.g. `/api`) is not part of the web routes, so only the origin is kept.
  static Uri page(String slug) {
    final base = Uri.parse(ApiConfig.baseUrl);
    return Uri(
      scheme: base.scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: '/$slug',
    );
  }

  static Future<void> open(String slug) async {
    final uri = page(slug);
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    } catch (_) {}
    if (!opened) {
      RapidToast.error(l10n.helpCannotOpen(uri.toString()));
    }
  }

  /// Small chooser so one "Terms & privacy" entry point reaches both pages.
  static Future<void> showSheet(BuildContext context) {
    final l10n = context.l10n;
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: RapidColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LegalRow(
                icon: PhosphorIconsRegular.fileText,
                label: l10n.settingsTerms,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  open(terms);
                },
              ),
              _LegalRow(
                icon: PhosphorIconsRegular.shieldCheck,
                label: l10n.settingsPrivacy,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  open(privacy);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegalRow extends StatelessWidget {
  const _LegalRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: PhosphorIcon(icon, size: 20, color: RapidColors.ink),
      title: Text(label, style: RapidTextStyles.bodyMedium),
      trailing: PhosphorIcon(context.forwardCaret,
          size: 14, color: RapidColors.inkMuted),
      onTap: onTap,
    );
  }
}
