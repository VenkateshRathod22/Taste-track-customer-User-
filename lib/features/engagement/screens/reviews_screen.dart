import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../data/review_models.dart';
import '../data/review_repository.dart';
import '../widgets/review_widgets.dart';
import '../../home/widgets/module_back_bar.dart';
import '../../home/widgets/page_shimmers.dart';

/// All reviews of a product, store/restaurant or doctor (arguments: a
/// [ReviewSubject]): summary + histogram (tap a row to filter by stars),
/// sort chips (newest, highest, lowest, with photos), infinite scroll.
class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key, this.subject, this.repository});

  static const route = '/reviews';

  final ReviewSubject? subject;
  final ReviewRepository? repository;

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  late final ReviewSubject? _subject = widget.subject ??
      (Get.arguments is ReviewSubject ? Get.arguments as ReviewSubject : null);
  late final ReviewRepository _repo =
      widget.repository ?? Get.find<ReviewRepository>();
  final _scroll = ScrollController();

  ReviewSort _sort = ReviewSort.newest;
  int? _stars;
  final List<PublicReview> _items = [];
  ReviewSummary? _summary;
  int _page = 0;
  int _lastPage = 1;
  bool _loading = false;
  bool _failed = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 400) {
        _loadMore();
      }
    });
    _reload();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    _generation++;
    setState(() {
      _items.clear();
      _page = 0;
      _lastPage = 1;
      _failed = false;
    });
    await _loadMore(force: true);
  }

  Future<void> _loadMore({bool force = false}) async {
    final subject = _subject;
    if (subject == null || (_loading && !force) || _page >= _lastPage) return;
    final generation = _generation;
    setState(() => _loading = true);
    try {
      final page = await _repo.fetch(subject,
          sort: _sort, rating: _stars, page: _page + 1);
      if (!mounted || generation != _generation) return;
      setState(() {
        _items.addAll(page.items);
        _summary = _stars == null && _sort != ReviewSort.photos
            ? page.summary
            : (_summary ?? page.summary);
        _page = page.currentPage;
        _lastPage = page.lastPage;
      });
    } catch (_) {
      if (mounted && generation == _generation) setState(() => _failed = true);
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _loading = false);
      }
    }
  }

  void _setSort(ReviewSort sort) {
    if (sort == _sort) return;
    _sort = sort;
    _reload();
  }

  void _setStars(int? stars) {
    _stars = stars == _stars ? null : stars;
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = _summary;
    final title = _subject?.title;

    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: PageBar(title: l10n.engReviewsTitle, subtitle: title),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: ListView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            if (summary != null && !summary.isEmpty) ...[
              ReviewSummaryCard(
                  summary: summary,
                  onStarsTap: _setStars,
                  selectedStars: _stars),
              const SizedBox(height: 12),
            ],
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final sort in ReviewSort.values) ...[
                    ChoiceChip(
                      label: Text(switch (sort) {
                        ReviewSort.newest => l10n.engReviewSortNewest,
                        ReviewSort.highest => l10n.engReviewSortHighest,
                        ReviewSort.lowest => l10n.engReviewSortLowest,
                        ReviewSort.photos => l10n.engReviewSortPhotos,
                      }),
                      selected: _sort == sort,
                      onSelected: (_) => _setSort(sort),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (_stars != null)
                    InputChip(
                      label: Text(l10n.engReviewStarsFilter(_stars!)),
                      onDeleted: () => _setStars(null),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            for (var i = 0; i < _items.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              ReviewTile(
                review: _items[i],
                showProduct: _subject?.kind != ReviewSubjectKind.product,
                onReported: (updated) => setState(() => _items[i] = updated),
              ),
            ],
            if (_loading && _items.isEmpty)
              const ListShimmer(
                leading: ShimmerLeading.circle,
                leadingSize: 36,
                lines: 3,
                cards: false,
                shrinkWrap: true,
                itemCount: 4,
              )
            else if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else if (_failed && _items.isEmpty)
              LoadErrorPage(onRetry: _reload)
            else if (_failed)
              LoadErrorInline(
                title: l10n.loadErrorMore,
                margin: const EdgeInsets.symmetric(vertical: 12),
                onRetry: _loadMore,
              )
            else if (_items.isEmpty)
              _Message(
                icon: PhosphorIconsRegular.chatCircleText,
                title: _stars != null || _sort == ReviewSort.photos
                    ? l10n.engReviewsNoneMatch
                    : l10n.engReviewsEmpty,
              ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          PhosphorIcon(icon, size: 40, color: RapidColors.inkMuted),
          const SizedBox(height: 12),
          Text(title, style: RapidTextStyles.body, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
