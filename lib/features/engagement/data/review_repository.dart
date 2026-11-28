import 'package:get/get.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/network/api_client.dart';
import 'review_models.dart';

/// Public review lists and the "report review" action (docs/ENGAGEMENT.md
/// §Reviews). Lists are public; the token is sent when signed in so the
/// server can mark the customer's own / reported reviews.
class ReviewRepository extends GetxService {
  ReviewRepository({SessionStore? sessionStore, ApiClient? apiClient})
      : _sessionStore = sessionStore ?? Get.find<SessionStore>(),
        _api = apiClient ?? ApiClient();

  final SessionStore _sessionStore;
  final ApiClient _api;

  bool get _signedIn => (_sessionStore.accessToken ?? '').isNotEmpty;

  ApiClient get _client {
    _api.setToken(_sessionStore.accessToken);
    return _api;
  }

  Future<ReviewPage> fetch(
    ReviewSubject subject, {
    ReviewSort sort = ReviewSort.newest,
    int? rating,
    int page = 1,
    int perPage = 15,
  }) async {
    final response = await _client.get(
      subject.path,
      query: {
        'sort': sort.name,
        'page': '$page',
        'per_page': '$perPage',
        if (rating != null) 'rating': '$rating',
      },
      // Doctor reviews sit behind sign-in; product / shop lists only use the
      // token to flag "reported by me".
      auth: _signedIn || subject.kind == ReviewSubjectKind.doctor,
    );
    final meta = response['meta'];
    final metaMap = meta is Map
        ? Map<String, dynamic>.from(meta)
        : const <String, dynamic>{};
    final data = response['data'];
    return ReviewPage(
      items: data is List
          ? data
              .whereType<Map>()
              .map((e) => PublicReview.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      summary: ReviewSummary.fromJson(
          Map<String, dynamic>.from(metaMap['summary'] as Map? ?? const {})),
      currentPage: (metaMap['current_page'] as num?)?.toInt() ?? page,
      lastPage: (metaMap['last_page'] as num?)?.toInt() ?? page,
    );
  }

  Future<void> report(int reviewId, String reason, {String? note}) async {
    await _client.post(
      '/api/reviews/$reviewId/report',
      body: {
        'reason': reason,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      },
      auth: true,
    );
  }
}
