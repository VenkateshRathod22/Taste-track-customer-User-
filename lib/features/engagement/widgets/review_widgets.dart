import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../data/review_models.dart';
import '../data/review_repository.dart';
import '../screens/reviews_screen.dart';
import 'review_photo_viewer.dart';
import 'report_review_sheet.dart';

/// Five stars, filled up to [rating] (rounded to the nearest half).
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.rating, this.size = 14});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final value = rating - i;
        final icon = value >= 0.75
            ? PhosphorIconsFill.star
            : value >= 0.25
                ? PhosphorIconsFill.starHalf
                : PhosphorIconsRegular.star;
        return PhosphorIcon(icon, size: size, color: RapidColors.warning);
      }),
    );
  }
}

/// Big average + count beside a 5→1 bar histogram.
class ReviewSummaryCard extends StatelessWidget {
  const ReviewSummaryCard(
      {super.key, required this.summary, this.onStarsTap, this.selectedStars});

  final ReviewSummary summary;

  /// Tapping a histogram row filters the list to those stars.
  final ValueChanged<int>? onStarsTap;
  final int? selectedStars;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 96,
          child: Column(
            children: [
              Text(summary.average.toStringAsFixed(1),
                  style: RapidTextStyles.displayLg.copyWith(fontSize: 34)),
              StarRow(rating: summary.average),
              const SizedBox(height: 4),
              Text(l10n.engReviewCount(summary.count),
                  style: RapidTextStyles.caption, textAlign: TextAlign.center),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            children: [
              for (final stars in const [5, 4, 3, 2, 1])
                InkWell(
                  onTap: onStarsTap == null ? null : () => onStarsTap!(stars),
                  borderRadius: RapidRadius.brMd,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Semantics(
                      label: l10n.engReviewStarsShare(
                          stars, summary.distribution[stars] ?? 0),
                      excludeSemantics: true,
                      child: Row(
                        children: [
                          SizedBox(
                            width: 14,
                            child: Text('$stars',
                                style: selectedStars == stars
                                    ? RapidTextStyles.captionBold
                                    : RapidTextStyles.caption),
                          ),
                          PhosphorIcon(PhosphorIconsFill.star,
                              size: 11, color: RapidColors.warning),
                          const SizedBox(width: 6),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                value: summary.share(stars),
                                minHeight: 6,
                                backgroundColor: RapidColors.surface2,
                                valueColor:
                                    AlwaysStoppedAnimation(RapidColors.warning),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 28,
                            child: Text('${summary.distribution[stars] ?? 0}',
                                textAlign: TextAlign.end,
                                style: RapidTextStyles.caption),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One review: author, stars, date, text, photo strip, the shop's reply,
/// and a ⋮ "Report" action (not on the customer's own review).
class ReviewTile extends StatelessWidget {
  const ReviewTile(
      {super.key,
      required this.review,
      this.showProduct = false,
      this.onReported});

  final PublicReview review;
  final bool showProduct;
  final ValueChanged<PublicReview>? onReported;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final date = review.createdAt == null
        ? null
        : DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
            .format(review.createdAt!.toLocal());
    final name =
        review.authorName.isEmpty ? l10n.engReviewAnonymous : review.authorName;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: RapidColors.accentSoft,
                child: Text(name.characters.first.toUpperCase(),
                    style: RapidTextStyles.captionBold),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: RapidTextStyles.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    Row(
                      children: [
                        StarRow(rating: review.rating.toDouble(), size: 12),
                        if (date != null) ...[
                          const SizedBox(width: 8),
                          Flexible(
                              child: Text(date,
                                  style: RapidTextStyles.caption,
                                  overflow: TextOverflow.ellipsis)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (!review.isMine)
                PopupMenuButton<String>(
                  tooltip: l10n.engReviewMore,
                  icon: PhosphorIcon(PhosphorIconsRegular.dotsThreeVertical,
                      size: 18, color: RapidColors.inkMuted),
                  onSelected: (_) async {
                    final reported =
                        await showReportReviewSheet(context, review);
                    if (reported) {
                      onReported?.call(review.copyWith(reportedByMe: true));
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'report',
                      enabled: !review.reportedByMe,
                      child: Text(review.reportedByMe
                          ? l10n.engReviewReported
                          : l10n.engReviewReport),
                    ),
                  ],
                ),
            ],
          ),
          if (showProduct && review.productTitle != null) ...[
            const SizedBox(height: 6),
            Text(review.productTitle!,
                style: RapidTextStyles.caption
                    .copyWith(color: RapidColors.inkMuted)),
          ],
          if (review.body != null) ...[
            const SizedBox(height: 8),
            Text(review.body!, style: RapidTextStyles.body),
          ],
          if (review.photos.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 72,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: review.photos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => Semantics(
                  button: true,
                  label: l10n.engReviewPhoto(i + 1, review.photos.length),
                  child: GestureDetector(
                    onTap: () =>
                        ReviewPhotoViewer.open(review.photos, initial: i),
                    child: ClipRRect(
                      borderRadius: RapidRadius.brMd,
                      child: Image.network(
                        review.photos[i],
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                            width: 72, height: 72, color: RapidColors.surface2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (review.sellerReply != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: RapidColors.surface2, borderRadius: RapidRadius.brMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.engReviewSellerReply,
                      style: RapidTextStyles.captionBold),
                  const SizedBox(height: 4),
                  Text(review.sellerReply!,
                      style: RapidTextStyles.body
                          .copyWith(color: RapidColors.inkMuted)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The reviews block on product / store / restaurant pages: summary,
/// histogram, the three newest reviews and "See all". Shows a quiet
/// "No reviews yet" line when there are none, nothing on a failed load.
class ReviewsPreviewSection extends StatefulWidget {
  const ReviewsPreviewSection(
      {super.key,
      required this.subject,
      this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 8)});

  final ReviewSubject subject;
  final EdgeInsets padding;

  @override
  State<ReviewsPreviewSection> createState() => _ReviewsPreviewSectionState();
}

class _ReviewsPreviewSectionState extends State<ReviewsPreviewSection> {
  ReviewPage? _page;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!Get.isRegistered<ReviewRepository>()) return;
    try {
      final page =
          await Get.find<ReviewRepository>().fetch(widget.subject, perPage: 3);
      if (mounted) setState(() => _page = page);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _openAll() =>
      AppNav.toNamed(ReviewsScreen.route, arguments: widget.subject);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final page = _page;
    if (_failed) return const SizedBox.shrink();
    if (page == null) {
      return Padding(
        padding: widget.padding,
        child: const SizedBox(
            height: 24,
            child: Center(child: LinearProgressIndicator(minHeight: 2))),
      );
    }

    return Container(
      color: RapidColors.surface,
      padding: widget.padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                  child: Text(l10n.engReviewsTitle,
                      style: RapidTextStyles.sectionTitle)),
              if (!page.summary.isEmpty)
                TextButton(onPressed: _openAll, child: Text(l10n.commonSeeAll)),
            ],
          ),
          if (page.summary.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 8),
              child: Text(l10n.engReviewsEmpty, style: RapidTextStyles.caption),
            )
          else ...[
            const SizedBox(height: 8),
            ReviewSummaryCard(summary: page.summary),
            const SizedBox(height: 4),
            for (final review in page.items) ...[
              const Divider(height: 1),
              ReviewTile(
                review: review,
                onReported: (updated) => setState(() {
                  _page = ReviewPage(
                    items: [
                      for (final r in page.items)
                        r.id == updated.id ? updated : r
                    ],
                    summary: page.summary,
                    currentPage: page.currentPage,
                    lastPage: page.lastPage,
                  );
                }),
              ),
            ],
            if (page.summary.count > page.items.length)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: RapidButton(
                  label: l10n.engReviewsSeeAll(page.summary.count),
                  variant: RapidButtonVariant.ghost,
                  onPressed: _openAll,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
