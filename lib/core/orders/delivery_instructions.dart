import 'package:flutter/widgets.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../i18n/l10n.dart';

/// Checkout's doorstep tiles — the server's `DeliveryInstruction` codes.
enum DeliveryInstructionCode {
  leaveAtDoor('leave_at_door'),
  noDoorbell('no_doorbell'),
  callOnArrival('call_on_arrival'),
  leaveWithSecurity('leave_with_security');

  const DeliveryInstructionCode(this.wire);

  /// The code the API takes and returns.
  final String wire;

  IconData get icon => switch (this) {
        leaveAtDoor => PhosphorIconsRegular.door,
        noDoorbell => PhosphorIconsRegular.bellSlash,
        callOnArrival => PhosphorIconsRegular.phoneCall,
        leaveWithSecurity => PhosphorIconsRegular.shieldCheck,
      };

  String label(AppLocalizations l10n) => switch (this) {
        leaveAtDoor => l10n.checkoutInstructionLeaveAtDoor,
        noDoorbell => l10n.checkoutInstructionNoDoorbell,
        callOnArrival => l10n.checkoutInstructionCallOnArrival,
        leaveWithSecurity => l10n.checkoutInstructionLeaveWithSecurity,
      };
}
