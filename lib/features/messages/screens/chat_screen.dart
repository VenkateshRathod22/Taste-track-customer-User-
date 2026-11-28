import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../controllers/chat_controller.dart';
import '../models/chat_models.dart';
import '../widgets/chat_seller_avatar.dart';
import '../../home/widgets/page_shimmers.dart';
import '../../home/widgets/module_back_bar.dart';

class ChatScreen extends GetView<ChatController> {
  const ChatScreen({super.key, required this.controllerTag});

  /// Per-page controller tag (see ChatBinding).
  final String controllerTag;

  @override
  String? get tag => controllerTag;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: RapidColors.surface,
      resizeToAvoidBottomInset: true,
      body: Obx(() {
        if (controller.isLoading.value && controller.thread.value == null) {
          return const SafeArea(
            child: Column(
              children: [
                ModuleBackBar(title: ''),
                Expanded(child: ChatShimmer()),
              ],
            ),
          );
        }

        if (controller.error.value.isNotEmpty &&
            controller.thread.value == null &&
            controller.error.value != l10n.chatNotFound) {
          return SafeArea(
            child: Column(
              children: [
                const ModuleBackBar(title: ''),
                Expanded(child: LoadErrorPage(onRetry: controller.load)),
              ],
            ),
          );
        }

        if (controller.error.value.isNotEmpty &&
            controller.thread.value == null) {
          return SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.error.value,
                      textAlign: TextAlign.center,
                      style: RapidTextStyles.body.copyWith(
                        color: RapidColors.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: Get.back,
                      child: Text(l10n.common2GoBack),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Column(
          children: [
            _ChatHeader(
              name: controller.counterpartName(l10n),
              statusLine: controller.statusLine(l10n),
              onBack: Get.back,
            ),
            Expanded(
              child: Obx(() {
                final items = controller.messages;
                if (items.isEmpty) {
                  return Center(
                    child: Text(
                      controller.emptyPrompt(l10n),
                      style: RapidTextStyles.body.copyWith(
                        color: RapidColors.inkMuted,
                      ),
                    ),
                  );
                }

                // Reversed so the thread opens at the newest message and
                // stays pinned there as messages arrive; scrolling to the top
                // pages in older history.
                final reversed = items.reversed.toList(growable: false);
                final hasOlder = controller.hasMoreBefore.value;
                final loadingOlder = controller.isLoadingOlder.value;

                return NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification.metrics.extentAfter < 200) {
                      controller.loadOlder();
                    }
                    return false;
                  },
                  child: ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: reversed.length + (hasOlder ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= reversed.length) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Center(
                            child: loadingOlder
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : TextButton(
                                    onPressed: controller.loadOlder,
                                    child: Text(l10n.chatLoadEarlier),
                                  ),
                          ),
                        );
                      }
                      final message = reversed[index];
                      if (message.isDayLabel) {
                        return _DayDivider(label: message.dayLabel ?? '');
                      }
                      if (message.isGap) return const SizedBox(height: 8);
                      return _MessageBubble(message: message);
                    },
                  ),
                );
              }),
            ),
            _QuickReplies(
              replies: controller.quickReplies(l10n),
              onTap: controller.sendMessage,
            ),
            _Composer(
              controller: controller.messageController,
              bottomInset: bottomInset,
              hint: controller.composerHint(l10n),
              onSend: () => controller.sendMessage(),
            ),
          ],
        );
      }),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({
    required this.name,
    required this.statusLine,
    required this.onBack,
  });

  final String name;
  final String statusLine;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(8, topInset + 4, 12, 12),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        border: Border(bottom: BorderSide(color: RapidColors.border)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: PhosphorIcon(
                context.isRtl
                    ? PhosphorIconsRegular.caretRight
                    : PhosphorIconsRegular.caretLeft,
                size: 22),
            style: IconButton.styleFrom(
              foregroundColor: RapidColors.ink,
            ),
          ),
          ChatSellerAvatar(
            name: name,
            size: 40,
            online: false,
            verified: false,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: RapidTextStyles.bodyMedium.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (statusLine.isNotEmpty)
                  Text(
                    statusLine,
                    style: RapidTextStyles.caption.copyWith(
                      color: RapidColors.inkMuted,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayDivider extends StatelessWidget {
  const _DayDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(child: Divider(color: RapidColors.border)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              label,
              style: RapidTextStyles.caption.copyWith(
                color: RapidColors.inkMuted,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(child: Divider(color: RapidColors.border)),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isMe = message.sender == ChatSender.me;

    // Directional throughout: in Arabic "mine" sits on the left and the
    // tail flips with it.
    return Align(
      alignment: isMe
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        margin: EdgeInsetsDirectional.only(
          bottom: 6,
          start: isMe ? 48 : 0,
          end: isMe ? 0 : 48,
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 14, 8),
        decoration: BoxDecoration(
          color: isMe ? RapidColors.primary : RapidColors.surface2,
          borderRadius: BorderRadiusDirectional.only(
            topStart: const Radius.circular(16),
            topEnd: const Radius.circular(16),
            bottomStart: Radius.circular(isMe ? 16 : 4),
            bottomEnd: Radius.circular(isMe ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                message.text,
                style: RapidTextStyles.body.copyWith(
                  fontSize: 15,
                  color: isMe ? RapidColors.onPrimary : RapidColors.ink,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.time,
                  style: RapidTextStyles.caption.copyWith(
                    fontSize: 11,
                    color: isMe
                        ? RapidColors.onPrimary.withValues(alpha: 0.75)
                        : RapidColors.inkMuted,
                  ),
                ),
                if (isMe && message.read) ...[
                  const SizedBox(width: 4),
                  PhosphorIcon(
                    PhosphorIcons.checks(),
                    size: 14,
                    color: RapidColors.onPrimary.withValues(alpha: 0.85),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickReplies extends StatelessWidget {
  const _QuickReplies({
    required this.replies,
    required this.onTap,
  });

  final List<String> replies;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    if (replies.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        itemCount: replies.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final reply = replies[index];
          return ActionChip(
            label: Text(reply),
            labelStyle: RapidTextStyles.caption.copyWith(
              fontSize: 13,
              color: RapidColors.ink,
            ),
            backgroundColor: RapidColors.surface2,
            side: BorderSide(color: RapidColors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            onPressed: () => onTap(reply),
          );
        },
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.bottomInset,
    required this.hint,
    required this.onSend,
  });

  final TextEditingController controller;
  final double bottomInset;
  final String hint;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        8,
        12,
        bottomInset > 0 ? 8 : bottomSafe + 8,
      ),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        border: Border(top: BorderSide(color: RapidColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: RapidColors.surface2,
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                maxLength: ChatController.maxMessageLength,
                style: RapidTextStyles.body.copyWith(fontSize: 15),
                decoration: RapidInputDecoration.borderless(
                  hintText: hint,
                  hintStyle: RapidTextStyles.body.copyWith(
                    color: RapidColors.inkMuted,
                    fontSize: 15,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                ).copyWith(counterText: ''),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: onSend,
            // The plane points "forward", so it mirrors in right-to-left.
            icon: Transform.flip(
              flipX: context.isRtl,
              child: PhosphorIcon(
                PhosphorIconsFill.paperPlaneTilt,
                size: 20,
                color: RapidColors.onPrimary,
              ),
            ),
            style: IconButton.styleFrom(
              backgroundColor: RapidColors.primary,
              foregroundColor: RapidColors.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
