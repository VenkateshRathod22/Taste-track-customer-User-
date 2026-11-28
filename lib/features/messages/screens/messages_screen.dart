import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../controllers/messages_controller.dart';
import '../models/chat_models.dart';
import '../widgets/chat_seller_avatar.dart';
import '../../home/widgets/page_shimmers.dart';
import '../../home/widgets/module_back_bar.dart';

class MessagesScreen extends GetView<MessagesController> {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleBackBar(title: l10n.profileMessages),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: _SearchBar(onChanged: controller.updateQuery),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.threads.isEmpty) {
                  return const ListShimmer(
                      leading: ShimmerLeading.circle,
                      leadingSize: 48,
                      cards: false,
                      itemCount: 8);
                }

                if (controller.error.value.isNotEmpty &&
                    controller.threads.isEmpty) {
                  // Scrollable so pull-to-refresh works here too.
                  return _PullToRefresh(
                    onRefresh: controller.load,
                    child: LoadErrorPage(onRetry: controller.load),
                  );
                }

                final threads = controller.filteredThreads;
                if (threads.isEmpty) {
                  return _PullToRefresh(
                    onRefresh: controller.load,
                    child: Text(
                      l10n.chatEmpty,
                      textAlign: TextAlign.center,
                      style: RapidTextStyles.body.copyWith(
                        color: RapidColors.inkMuted,
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: controller.load,
                  child: ListView.separated(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: threads.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      indent: 84,
                      color: RapidColors.border,
                    ),
                    itemBuilder: (context, index) {
                      final thread = threads[index];
                      return _ThreadRow(
                        thread: thread,
                        onTap: () => controller.open(thread),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

/// Centred content that can still be pulled down to refresh.
class _PullToRefresh extends StatelessWidget {
  const _PullToRefresh({required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: RapidColors.surface2,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        onChanged: onChanged,
        style: RapidTextStyles.body.copyWith(fontSize: 15),
        decoration: RapidInputDecoration.borderless(
          hintText: context.l10n.chatSearchHint,
          hintStyle: RapidTextStyles.body.copyWith(
            color: RapidColors.inkMuted,
            fontSize: 15,
          ),
          prefixIcon: PhosphorIcon(
            PhosphorIcons.magnifyingGlass(),
            size: 18,
            color: RapidColors.inkMuted,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

class _ThreadRow extends StatelessWidget {
  const _ThreadRow({
    required this.thread,
    required this.onTap,
  });

  final ChatThread thread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasUnread = thread.unreadCount > 0;
    final name = thread.displayName(l10n);
    final timeLabel = thread.timeLabel(l10n);
    final preview = thread.previewFromMe
        ? l10n.chatYouPrefix(thread.preview)
        : (thread.preview.isEmpty ? l10n.chatNoMessages : thread.preview);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChatSellerAvatar(
              name: name,
              size: 48,
              online: false,
              verified: false,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: RapidTextStyles.bodyMedium.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (timeLabel.isNotEmpty)
                        Text(
                          timeLabel,
                          style: RapidTextStyles.caption.copyWith(
                            color: hasUnread
                                ? RapidColors.primary
                                : RapidColors.inkMuted,
                            fontWeight:
                                hasUnread ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          preview,
                          style: RapidTextStyles.body.copyWith(
                            fontSize: 14,
                            color: hasUnread
                                ? RapidColors.ink
                                : RapidColors.inkMuted,
                            fontWeight:
                                hasUnread ? FontWeight.w500 : FontWeight.w400,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasUnread) ...[
                        const SizedBox(width: 8),
                        Container(
                          constraints: const BoxConstraints(minWidth: 20),
                          height: 20,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: RapidColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${thread.unreadCount}',
                            style: RapidTextStyles.captionBold.copyWith(
                              color: RapidColors.surface,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: RapidColors.surface2,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      // "Order RM-123 · Rider" — which conversation this is.
                      '${thread.orderTag(l10n)} · ${thread.type.label(l10n)}',
                      style: RapidTextStyles.caption.copyWith(
                        fontSize: 11,
                        color: RapidColors.inkMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
