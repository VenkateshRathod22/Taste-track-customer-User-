import 'package:get/get.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/network/api_client.dart';
import '../../../core/payments/models/payment_models.dart';

/// One page of `GET /api/wallet`: the balance plus a slice of history.
class WalletPage {
  const WalletPage({
    required this.snapshot,
    required this.currentPage,
    required this.lastPage,
  });

  final WalletSnapshot snapshot;
  final int currentPage;
  final int lastPage;

  bool get hasMore => currentPage < lastPage;
}

/// Paged wallet history. The shared payment repository only reads the first
/// page; the wallet screen needs the `meta.last_page` to scroll further.
class WalletHistoryRepository {
  WalletHistoryRepository({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  Future<WalletPage> fetch({int page = 1, int perPage = 20}) async {
    _api.setToken(Get.find<SessionStore>().accessToken);
    final response = await _api.get(
      '/api/wallet',
      query: {'page': '$page', 'per_page': '$perPage'},
      auth: true,
    );
    final meta = response['meta'] is Map
        ? Map<String, dynamic>.from(response['meta'] as Map)
        : const <String, dynamic>{};
    return WalletPage(
      snapshot: WalletSnapshot.fromJson(
        Map<String, dynamic>.from(response['data'] as Map? ?? const {}),
      ),
      currentPage: meta['current_page'] as int? ?? page,
      lastPage: meta['last_page'] as int? ?? page,
    );
  }
}
