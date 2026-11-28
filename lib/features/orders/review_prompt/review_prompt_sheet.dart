import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/orders/models/review_prompt.dart';
import '../controllers/rate_controller.dart';
import '../widgets/star_rating_input.dart';

/// How the sheet was closed.
enum ReviewPromptResult { submitted, notNow, rateItems, closed }

/// "How was your order from X?" — store stars, an optional comment, Submit /
/// Not now, and (when the order had products) a link to the full rating
/// screen for per-item stars.
class ReviewPromptSheet extends StatefulWidget {
  const ReviewPromptSheet({
    super.key,
    required this.prompt,
    required this.onSubmit,
  });

  final ReviewPrompt prompt;

  /// Sends the rating; resolves to an error message, or null on success.
  final Future<String?> Function(int stars, String comment) onSubmit;

  static Future<ReviewPromptResult> show(
    BuildContext context, {
    required ReviewPrompt prompt,
    required Future<String?> Function(int stars, String comment) onSubmit,
  }) async {
    final result = await showModalBottomSheet<ReviewPromptResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: RapidColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ReviewPromptSheet(prompt: prompt, onSubmit: onSubmit),
    );
    return result ?? ReviewPromptResult.closed;
  }

  @override
  State<ReviewPromptSheet> createState() => _ReviewPromptSheetState();
}

class _ReviewPromptSheetState extends State<ReviewPromptSheet> {
  final _comment = TextEditingController();
  int _stars = 0;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_stars == 0 || _submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final error = await widget.onSubmit(_stars, _comment.text);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(ReviewPromptResult.submitted);
      return;
    }
    setState(() {
      _submitting = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final prompt = widget.prompt;
    final storeName = (prompt.storeName?.trim().isNotEmpty ?? false)
        ? prompt.storeName!.trim()
        : l10n.rateStoreFallback;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: RapidColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 18),
            _StoreLogo(url: prompt.storeLogoUrl),
            const SizedBox(height: 12),
            Text(
              l10n.reviewPromptTitle(storeName),
              textAlign: TextAlign.center,
              style:
                  RapidTextStyles.sectionTitle.copyWith(color: RapidColors.ink),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.reviewPromptSubtitle,
              textAlign: TextAlign.center,
              style: RapidTextStyles.caption,
            ),
            const SizedBox(height: 16),
            StarRatingInput(
              rating: _stars,
              size: 36,
              spacing: 4,
              onChanged: _submitting ? null : (v) => setState(() => _stars = v),
            ),
            if (_stars > 0) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _comment,
                maxLines: 3,
                minLines: 2,
                maxLength: RateController.maxCommentLength,
                style: RapidTextStyles.body,
                decoration: InputDecoration(
                  hintText: l10n.rateCommentHint,
                  counterText: '',
                  filled: true,
                  fillColor: RapidColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: RapidRadius.brMd,
                    borderSide: BorderSide(color: RapidColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: RapidRadius.brMd,
                    borderSide: BorderSide(color: RapidColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: RapidRadius.brMd,
                    borderSide:
                        BorderSide(color: RapidColors.primary, width: 1.5),
                  ),
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style:
                    RapidTextStyles.caption.copyWith(color: RapidColors.danger),
              ),
            ],
            const SizedBox(height: 16),
            RapidButton(
              label: l10n.rateSubmit,
              loading: _submitting,
              onPressed: _stars == 0 || _submitting ? null : _submit,
            ),
            if (prompt.items.isNotEmpty)
              TextButton(
                onPressed: _submitting
                    ? null
                    : () =>
                        Navigator.of(context).pop(ReviewPromptResult.rateItems),
                child: Text(
                  l10n.reviewPromptRateItems,
                  style: RapidTextStyles.captionBold
                      .copyWith(color: RapidColors.accentStrong),
                ),
              ),
            RapidButton(
              label: l10n.reviewPromptNotNow,
              variant: RapidButtonVariant.ghost,
              onPressed: _submitting
                  ? null
                  : () => Navigator.of(context).pop(ReviewPromptResult.notNow),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoreLogo extends StatelessWidget {
  const _StoreLogo({this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final fallback = PhosphorIcon(PhosphorIconsRegular.storefront,
        color: RapidColors.ink, size: 26);
    return Container(
      width: 60,
      height: 60,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: RapidColors.accentSoft,
        shape: BoxShape.circle,
        border: Border.all(color: RapidColors.border),
      ),
      child: url == null
          ? Center(child: fallback)
          : Image.network(
              url!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Center(child: fallback),
            ),
    );
  }
}
