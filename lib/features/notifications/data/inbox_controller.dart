import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/chat/chat_repository.dart';
import '../../../core/network/api_client.dart';
import 'inbox_models.dart';

/// Unread counters for the home bell and the profile "Messages" row, plus the
/// notification list itself. Kept app-wide so every badge agrees.
class InboxController extends GetxService {
  InboxController({required SessionStore sessionStore, ApiClient? apiClient})
      : _session = sessionStore,
        _rawApi = apiClient ?? ApiClient();

  final SessionStore _session;
  final ApiClient _rawApi;

  final items = <InboxNotification>[].obs;
  final unreadNotifications = 0.obs;
  final unreadMessages = 0.obs;
  final isLoading = false.obs;
  final loadFailed = false.obs;

  /// Paging through `meta.last_page`, driven by the inbox list's scroll.
  final isLoadingMore = false.obs;
  final hasMore = false.obs;
  int _page = 1;

  ApiClient get _api => _rawApi..setToken(_session.accessToken);
  bool get _signedIn => _session.accessToken != null;

  /// Cheap counters only; safe to call on every home visit or push.
  Future<void> refreshCounts() async {
    if (!_signedIn) {
      unreadNotifications.value = 0;
      unreadMessages.value = 0;
      return;
    }
    try {
      final response =
          await _api.get('/api/notifications/unread-count', auth: true);
      final data = Map<String, dynamic>.from(response['data'] as Map? ?? {});
      unreadNotifications.value = data['unread_count'] as int? ?? 0;
    } catch (error) {
      debugPrint('notification count failed: $error');
    }
    try {
      final threads = await Get.find<ChatRepository>().fetchConversations();
      unreadMessages.value =
          threads.fold<int>(0, (sum, t) => sum + t.unreadCount);
    } catch (error) {
      debugPrint('message count failed: $error');
    }
  }

  Future<void> load() async {
    if (!_signedIn) return;
    isLoading.value = true;
    loadFailed.value = false;
    try {
      final response = await _fetchPage(1);
      items.assignAll(_parse(response));
      _applyMeta(response, 1);
    } catch (error) {
      loadFailed.value = true;
      debugPrint('notifications load failed: $error');
    } finally {
      isLoading.value = false;
    }
  }

  /// Next page; failures stay quiet so the next scroll simply retries.
  Future<void> loadMore() async {
    if (!_signedIn ||
        isLoading.value ||
        isLoadingMore.value ||
        !hasMore.value) {
      return;
    }
    isLoadingMore.value = true;
    try {
      final next = _page + 1;
      final response = await _fetchPage(next);
      final seen = items.map((n) => n.id).toSet();
      items.addAll(_parse(response).where((n) => !seen.contains(n.id)));
      _applyMeta(response, next);
    } catch (error) {
      debugPrint('notifications page failed: $error');
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<Map<String, dynamic>> _fetchPage(int page) => _api.get(
        '/api/notifications',
        query: {'page': '$page'},
        auth: true,
      );

  Iterable<InboxNotification> _parse(Map<String, dynamic> response) =>
      (response['data'] as List? ?? const [])
          .whereType<Map>()
          .map((n) => InboxNotification.fromJson(Map<String, dynamic>.from(n)));

  void _applyMeta(Map<String, dynamic> response, int requested) {
    final meta = response['meta'];
    if (meta is! Map) {
      hasMore.value = false;
      return;
    }
    if (meta['unread_count'] is int) {
      unreadNotifications.value = meta['unread_count'] as int;
    }
    _page = meta['current_page'] as int? ?? requested;
    final last = meta['last_page'] as int? ?? _page;
    hasMore.value = _page < last;
  }

  Future<void> markRead(InboxNotification item) async {
    if (item.isRead) return;
    final index = items.indexWhere((n) => n.id == item.id);
    if (index >= 0) items[index] = item.markedRead();
    if (unreadNotifications.value > 0) unreadNotifications.value--;
    try {
      await _api.post('/api/notifications/${item.id}/read', auth: true);
    } catch (error) {
      debugPrint('mark read failed: $error');
    }
  }

  Future<void> markAllRead() async {
    items.assignAll(items.map((n) => n.markedRead()));
    unreadNotifications.value = 0;
    try {
      await _api.post('/api/notifications/read-all', auth: true);
    } catch (error) {
      debugPrint('mark all read failed: $error');
    }
  }

  void clear() {
    items.clear();
    unreadNotifications.value = 0;
    unreadMessages.value = 0;
    hasMore.value = false;
    _page = 1;
  }
}
