import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../i18n/l10n.dart';
import '../network/connection_status.dart';

/// The app's two "couldn't load" states, so a failure looks and reads the
/// same on every screen:
///
/// * [LoadErrorPage] — the whole screen (or tab body) has nothing to show.
/// * [LoadErrorInline] — one part failed (a section, a sheet's payment
///   methods, the next page of a list) while the rest of the screen works.
///
/// Both say "You're offline" when the last request never reached the server
/// ([ConnectionStatus]) and "Something went wrong" otherwise. A screen
/// passes [title] only when the context isn't obvious from where it sits.
/// Not-found and empty states are not errors and keep their own copy.
class LoadErrorPage extends StatelessWidget {
  const LoadErrorPage({super.key, required this.onRetry, this.title});

  /// May return a Future: the button shows a spinner until it completes.
  final FutureOr<void> Function() onRetry;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Obx(() {
      final offline = ConnectionStatus.offline.value;
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 32, 28, 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: RapidColors.accentSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: PhosphorIcon(
                      offline
                          ? PhosphorIconsRegular.wifiSlash
                          : PhosphorIconsRegular.cloudWarning,
                      size: 28,
                      color: RapidColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title ??
                      (offline
                          ? l10n.loadErrorOfflineTitle
                          : l10n.commonSomethingWentWrong),
                  textAlign: TextAlign.center,
                  style: RapidTextStyles.heading.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  offline
                      ? l10n.loadErrorOfflineBody
                      : l10n.loadErrorFailedBody,
                  textAlign: TextAlign.center,
                  style: RapidTextStyles.body.copyWith(
                    fontSize: 13.5,
                    height: 1.45,
                    color: RapidColors.inkMuted,
                  ),
                ),
                const SizedBox(height: 18),
                _RetryButton(onRetry: onRetry),
              ],
            ),
          ),
        ),
      );
    });
  }
}

/// One failed part of a screen: a slim card with the reason and Retry.
class LoadErrorInline extends StatelessWidget {
  const LoadErrorInline({
    super.key,
    required this.onRetry,
    this.title,
    this.margin = EdgeInsets.zero,
  });

  /// May return a Future: Retry shows a spinner until it completes.
  final FutureOr<void> Function() onRetry;

  /// What failed ("Couldn't load payment methods"); defaults by cause.
  final String? title;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Obx(() {
      final offline = ConnectionStatus.offline.value;
      return Container(
        margin: margin,
        padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 6, 10),
        decoration: BoxDecoration(
          color: RapidColors.surface2,
          borderRadius: RapidRadius.brLg,
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: RapidColors.surface,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: PhosphorIcon(
                  offline
                      ? PhosphorIconsRegular.wifiSlash
                      : PhosphorIconsRegular.cloudWarning,
                  size: 17,
                  color: RapidColors.inkMuted,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title ??
                        (offline
                            ? l10n.loadErrorOfflineTitle
                            : l10n.loadErrorInlineTitle),
                    style: RapidTextStyles.bodyMedium.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    offline
                        ? l10n.loadErrorInlineOfflineBody
                        : l10n.loadErrorInlineFailedBody,
                    style: RapidTextStyles.caption.copyWith(
                      fontSize: 12,
                      color: RapidColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            _RetryButton(onRetry: onRetry, compact: true),
          ],
        ),
      );
    });
  }
}

/// Retry with a spinner while a Future-returning retry runs, so a tap
/// visibly does something even when the screen keeps its error state.
class _RetryButton extends StatefulWidget {
  const _RetryButton({required this.onRetry, this.compact = false});

  final FutureOr<void> Function() onRetry;
  final bool compact;

  @override
  State<_RetryButton> createState() => _RetryButtonState();
}

class _RetryButtonState extends State<_RetryButton> {
  bool _busy = false;

  Future<void> _retry() async {
    if (_busy) return;
    final result = widget.onRetry();
    if (result is! Future) return;
    setState(() => _busy = true);
    try {
      await result;
    } catch (_) {
      // The screen shows the outcome; a failed retry keeps this state.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (widget.compact) {
      return TextButton(
        onPressed: _busy ? null : _retry,
        style: TextButton.styleFrom(
          foregroundColor: RapidColors.primary,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          minimumSize: const Size(0, 36),
          textStyle: RapidTextStyles.captionBold.copyWith(fontSize: 13.5),
        ),
        child: _busy
            ? SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: RapidColors.primary),
              )
            : Text(l10n.commonRetry),
      );
    }
    return RapidButton(
      label: l10n.common2TryAgain,
      variant: RapidButtonVariant.primary,
      expand: false,
      loading: _busy,
      icon: const PhosphorIcon(PhosphorIconsRegular.arrowClockwise, size: 16),
      onPressed: _retry,
    );
  }
}
