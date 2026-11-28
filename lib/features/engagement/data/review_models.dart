/// One public review (`GET /api/products/{id}/reviews`, `/api/shops/{slug}/reviews`).
class PublicReview {
  const PublicReview({
    required this.id,
    required this.rating,
    this.body,
    this.photos = const [],
    required this.authorName,
    this.authorAvatar,
    this.productTitle,
    this.sellerReply,
    this.repliedAt,
    this.createdAt,
    this.isMine = false,
    this.reportedByMe = false,
  });

  final int id;
  final int rating;
  final String? body;
  final List<String> photos;
  final String authorName;
  final String? authorAvatar;
  final String? productTitle;
  final String? sellerReply;
  final DateTime? repliedAt;
  final DateTime? createdAt;
  final bool isMine;
  final bool reportedByMe;

  PublicReview copyWith({bool? reportedByMe}) => PublicReview(
        id: id,
        rating: rating,
        body: body,
        photos: photos,
        authorName: authorName,
        authorAvatar: authorAvatar,
        productTitle: productTitle,
        sellerReply: sellerReply,
        repliedAt: repliedAt,
        createdAt: createdAt,
        isMine: isMine,
        reportedByMe: reportedByMe ?? this.reportedByMe,
      );

  factory PublicReview.fromJson(Map<String, dynamic> json) {
    final author = json['author'];
    final product = json['product'];
    final photos = json['photos'];
    String? text(Object? v) {
      final s = v?.toString().trim() ?? '';
      return s.isEmpty ? null : s;
    }

    return PublicReview(
      id: _int(json['id']),
      rating: _int(json['rating']).clamp(0, 5),
      body: text(json['body']),
      photos: photos is List
          ? photos
              .map((e) => '$e')
              .where((e) => e.isNotEmpty && e != '#')
              .toList()
          : const [],
      authorName: author is Map ? (text(author['name']) ?? '') : '',
      authorAvatar: author is Map ? text(author['avatar']) : null,
      productTitle: product is Map ? text(product['title']) : null,
      sellerReply: text(json['seller_reply']),
      repliedAt: DateTime.tryParse('${json['replied_at'] ?? ''}'),
      createdAt: DateTime.tryParse('${json['created_at'] ?? ''}'),
      isMine: json['is_mine'] == true,
      reportedByMe: json['reported_by_me'] == true,
    );
  }
}

/// Average, count and the 5→1 histogram of the visible reviews.
class ReviewSummary {
  const ReviewSummary({
    this.average = 0,
    this.count = 0,
    this.withPhotos = 0,
    this.distribution = const {},
  });

  final double average;
  final int count;
  final int withPhotos;

  /// stars (1–5) → number of reviews.
  final Map<int, int> distribution;

  bool get isEmpty => count == 0;

  /// Share of reviews with [stars], 0–1.
  double share(int stars) =>
      count == 0 ? 0 : (distribution[stars] ?? 0) / count;

  factory ReviewSummary.fromJson(Map<String, dynamic> json) {
    final raw = json['distribution'];
    final distribution = <int, int>{};
    if (raw is Map) {
      raw.forEach((key, value) {
        final stars = int.tryParse('$key');
        if (stars != null) distribution[stars] = _int(value);
      });
    }
    final avg = json['avg_rating'];
    return ReviewSummary(
      average: avg is num ? avg.toDouble() : double.tryParse('$avg') ?? 0,
      count: _int(json['review_count']),
      withPhotos: _int(json['with_photos']),
      distribution: distribution,
    );
  }
}

class ReviewPage {
  const ReviewPage({
    required this.items,
    required this.summary,
    this.currentPage = 1,
    this.lastPage = 1,
  });

  final List<PublicReview> items;
  final ReviewSummary summary;
  final int currentPage;
  final int lastPage;

  bool get hasMore => currentPage < lastPage;
}

/// What a review list is about.
enum ReviewSubjectKind { product, shop, doctor }

class ReviewSubject {
  const ReviewSubject(this.kind, this.ref, {this.title});

  const ReviewSubject.product(int id, {String? title})
      : this(ReviewSubjectKind.product, '$id', title: title);

  const ReviewSubject.shop(String slug, {String? title})
      : this(ReviewSubjectKind.shop, slug, title: title);

  /// Store-level ratings of the doctor's consultations (signed in).
  const ReviewSubject.doctor(int id, {String? title})
      : this(ReviewSubjectKind.doctor, '$id', title: title);

  final ReviewSubjectKind kind;
  final String ref;
  final String? title;

  String get path => switch (kind) {
        ReviewSubjectKind.product => '/api/products/$ref/reviews',
        ReviewSubjectKind.shop =>
          '/api/shops/${Uri.encodeComponent(ref)}/reviews',
        ReviewSubjectKind.doctor => '/api/doctors/$ref/reviews',
      };
}

/// Sort orders the API accepts.
enum ReviewSort { newest, highest, lowest, photos }

/// Reasons a review can be reported for (ReviewReport::REASONS).
const reviewReportReasons = [
  'spam',
  'offensive',
  'fake',
  'irrelevant',
  'personal_info',
  'other',
];

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
