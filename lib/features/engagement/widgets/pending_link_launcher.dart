import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/notifications/notification_service.dart';
import '../data/link_opener.dart';

/// Opens a content link held while the customer signed in or finished
/// account setup (PendingLinkStore) once the app shell is on screen — on top
/// of Home, so Back lands somewhere sensible. A notification that cold-started
/// the app while the splash sent the customer to location setup first opens
/// here too.
class PendingLinkLauncher extends StatefulWidget {
  const PendingLinkLauncher({super.key, required this.child});

  final Widget child;

  @override
  State<PendingLinkLauncher> createState() => _PendingLinkLauncherState();
}

class _PendingLinkLauncherState extends State<PendingLinkLauncher> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      EngagementLinkOpener.openPending();
      if (Get.isRegistered<NotificationService>()) {
        Get.find<NotificationService>().openPendingLaunch();
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
