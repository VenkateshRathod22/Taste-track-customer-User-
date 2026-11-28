import 'package:get/get.dart';
import 'package:rapidmart_realtime/rapidmart_realtime.dart' show ClientMessageId;

import '../auth/session_store.dart';
import '../network/api_client.dart';
import '../network/api_exception.dart';
import '../../features/messages/models/chat_models.dart';

class ChatRepository extends GetxService {
  ChatRepository({
    SessionStore? sessionStore,
    ApiClient? apiClient,
  })  : _sessionStore = sessionStore ?? Get.find<SessionStore>(),
        _api = apiClient ?? ApiClient();

  final SessionStore _sessionStore;
  final ApiClient _api;

  ApiClient get _client {
    _api.setToken(_sessionStore.accessToken);
    return _api;
  }

  Future<List<ChatThread>> fetchConversations() async {
    final response = await _client.get('/api/chat/conversations', auth: true);

    return (response['data'] as List? ?? const [])
        .whereType<Map>()
        .map((c) => ChatThread.fromJson(Map<String, dynamic>.from(c)))
        .toList(growable: false);
  }

  Future<ChatThread> fetchConversation(int id, {int? afterId}) async =>
      (await fetchConversationPage(id, afterId: afterId)).thread;

  /// A thread plus whether older history exists. [afterId] is the live
  /// catch-up; [beforeId] pages back through history (50 at a time).
  Future<ChatThreadPage> fetchConversationPage(
    int id, {
    int? afterId,
    int? beforeId,
  }) async {
    final response = await _client.get(
      '/api/chat/conversations/$id',
      query: {
        if (afterId != null) 'after_id': '$afterId',
        if (afterId == null && beforeId != null) 'before_id': '$beforeId',
      },
      auth: true,
    );

    return ChatThreadPage.fromResponse(response);
  }

  /// Get-or-create the rider thread for [orderId].
  Future<ChatThreadPage> openRiderChat(int orderId) async {
    final response = await _client.get(
      '/api/chat/orders/$orderId/rider',
      auth: true,
    );

    return ChatThreadPage.fromResponse(response);
  }

  /// Sends with an idempotency key ([clientMessageId], generated when not
  /// given) and retries once when the reply was lost (network error, 5xx):
  /// the server returns the message it already stored instead of saving it
  /// twice, so a flaky connection never shows the other side a duplicate.
  Future<ChatMessage> sendMessage(int conversationId, String body,
      {String? clientMessageId}) async {
    final key = clientMessageId ?? ClientMessageId.generate();
    Future<Map<String, dynamic>> post() => _client.post(
          '/api/chat/conversations/$conversationId/messages',
          body: {'body': body, 'client_message_id': key},
          auth: true,
        );

    Map<String, dynamic> response;
    try {
      response = await post();
    } on ApiException catch (e) {
      final status = e.statusCode;
      if (status != null && status < 500) rethrow;
      response = await post();
    } catch (_) {
      response = await post();
    }

    return ChatMessage.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  Future<void> markRead(int conversationId) async {
    await _client.post(
      '/api/chat/conversations/$conversationId/read',
      auth: true,
    );
  }
}

/// One response of the thread endpoints: the thread (with a page of
/// messages, oldest first) and `meta.has_more_before`.
class ChatThreadPage {
  const ChatThreadPage({required this.thread, this.hasMoreBefore = false});

  final ChatThread thread;
  final bool hasMoreBefore;

  factory ChatThreadPage.fromResponse(Map<String, dynamic> response) {
    final meta = response['meta'];
    return ChatThreadPage(
      thread: ChatThread.fromJson(
        Map<String, dynamic>.from(response['data'] as Map),
      ),
      hasMoreBefore: meta is Map && meta['has_more_before'] == true,
    );
  }
}
