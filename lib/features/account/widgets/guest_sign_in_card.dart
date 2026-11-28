import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/auth/auth_gate.dart';
import '../../../core/i18n/l10n.dart';

/// Guest mode: what an account adds, and the way in. Signing in from here
/// returns to this screen with the account loaded (AuthGate).
class GuestSignInCard extends StatelessWidget {
  const GuestSignInCard({
    super.key,
    this.title,
    this.body,
    this.icon = PhosphorIconsRegular.userCircle,
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
  });

  /// Defaults to the general "Sign in for the full experience".
  final String? title;
  final String? body;
  final IconData icon;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: RapidColors.accentSoft,
        borderRadius: RapidRadius.brCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: RapidColors.surface,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: PhosphorIcon(icon, size: 26, color: RapidColors.primary),
            ),
          ),
          const SizedBox(height: 14),
          Text(title ?? l10n.guestSignInTitle,
              style: RapidTextStyles.cardTitle),
          const SizedBox(height: 6),
          Text(
            body ?? l10n.guestSignInBody,
            style:
                RapidTextStyles.callout.copyWith(color: RapidColors.inkMuted),
          ),
          const SizedBox(height: 16),
          RapidButton(
            label: l10n.guestSignInButton,
            onPressed: AuthGate.require,
          ),
        ],
      ),
    );
  }
}
