import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../data/favourites_controller.dart';
import '../data/review_models.dart';
import '../data/review_repository.dart';

String reviewReportReasonLabel(BuildContext context, String reason) {
  final l10n = context.l10n;
  return switch (reason) {
    'spam' => l10n.engReportSpam,
    'offensive' => l10n.engReportOffensive,
    'fake' => l10n.engReportFake,
    'irrelevant' => l10n.engReportIrrelevant,
    'personal_info' => l10n.engReportPersonalInfo,
    _ => l10n.engReportOther,
  };
}

/// "Report review" bottom sheet: a reason and an optional note, sent to the
/// moderation queue. Returns true when the report was filed (or already was).
Future<bool> showReportReviewSheet(
    BuildContext context, PublicReview review) async {
  if (!(FavouritesController.maybe?.signedIn ?? true)) {
    RapidToast.info(context.l10n.engReportSignIn);
    return false;
  }
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: RapidColors.surface,
    builder: (_) => _ReportSheet(review: review),
  );
  return result ?? false;
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.review});

  final PublicReview review;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  String? _reason;
  final _note = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final reason = _reason;
    if (reason == null) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await Get.find<ReviewRepository>()
          .report(widget.review.id, reason, note: _note.text);
      if (!mounted) return;
      Navigator.of(context).pop(true);
      RapidToast.success(context.l10n.engReportThanks);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.common2NetworkError);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.engReportTitle, style: RapidTextStyles.title),
            const SizedBox(height: 4),
            Text(l10n.engReportBody, style: RapidTextStyles.caption),
            const SizedBox(height: 12),
            RadioGroup<String>(
              groupValue: _reason,
              onChanged: (value) => setState(() => _reason = value),
              child: Column(
                children: [
                  for (final reason in reviewReportReasons)
                    RadioListTile<String>(
                      value: reason,
                      contentPadding: EdgeInsets.zero,
                      title: Text(reviewReportReasonLabel(context, reason),
                          style: RapidTextStyles.body),
                    ),
                ],
              ),
            ),
            TextField(
              controller: _note,
              maxLength: 500,
              maxLines: 3,
              minLines: 1,
              decoration: InputDecoration(hintText: l10n.engReportNoteHint),
            ),
            if (_error != null) ...[
              Text(_error!,
                  style: RapidTextStyles.caption
                      .copyWith(color: RapidColors.danger)),
              const SizedBox(height: 8),
            ],
            RapidButton(
              label: l10n.engReportSend,
              loading: _sending,
              onPressed: _reason == null || _sending ? null : _send,
            ),
          ],
        ),
      ),
    );
  }
}
