import 'dart:typed_data';

import 'package:get/get.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/network/api_client.dart';
import '../models/support_ticket.dart';

/// `/api/support/*`: categories, the user's tickets, replies, close / reopen.
/// Photos go through the private upload flow (`support-attachments`) and
/// the stable `path` is sent with the message.
class SupportRepository {
  SupportRepository({SessionStore? sessionStore, ApiClient? apiClient})
      : _sessionStore = sessionStore ?? Get.find<SessionStore>(),
        _api = apiClient ?? ApiClient();

  final SessionStore _sessionStore;
  final ApiClient _api;

  ApiClient get _client {
    _api.setToken(_sessionStore.accessToken);
    return _api;
  }

  SupportTicket _ticket(Map<String, dynamic> response) =>
      SupportTicket.fromJson(
          Map<String, dynamic>.from(response['data'] as Map));

  Future<List<SupportCategory>> categories() async {
    final response = await _client.get('/api/support/categories', auth: true);
    return (response['data'] as List? ?? const [])
        .whereType<Map>()
        .map((c) => SupportCategory.fromJson(Map<String, dynamic>.from(c)))
        .toList(growable: false);
  }

  Future<SupportTicketPage> tickets({int page = 1}) async {
    final response = await _client.get('/api/support/tickets',
        query: {'page': '$page'}, auth: true);
    return SupportTicketPage.fromJson(response, page: page);
  }

  Future<int> unreadCount() async {
    final response =
        await _client.get('/api/support/tickets/unread-count', auth: true);
    return ((response['data'] as Map?)?['count'] as num?)?.toInt() ?? 0;
  }

  Future<SupportTicket> ticket(int id) async =>
      _ticket(await _client.get('/api/support/tickets/$id', auth: true));

  Future<SupportTicket> open({
    required String category,
    required String message,
    String? subject,
    int? orderId,
    int? parcelId,
    List<String> attachments = const [],
  }) async =>
      _ticket(await _client.post('/api/support/tickets', auth: true, body: {
        'category': category,
        'message': message,
        if (subject != null && subject.trim().isNotEmpty)
          'subject': subject.trim(),
        if (orderId != null) 'order_id': orderId,
        if (parcelId != null) 'parcel_request_id': parcelId,
        if (attachments.isNotEmpty) 'attachments': attachments,
      }));

  Future<SupportTicket> reply(int id, String body,
          {List<String> attachments = const []}) async =>
      _ticket(await _client
          .post('/api/support/tickets/$id/messages', auth: true, body: {
        'body': body,
        if (attachments.isNotEmpty) 'attachments': attachments,
      }));

  Future<SupportTicket> close(int id) async =>
      _ticket(await _client.post('/api/support/tickets/$id/close', auth: true));

  Future<SupportTicket> reopen(int id) async => _ticket(
      await _client.post('/api/support/tickets/$id/reopen', auth: true));

  /// Uploads one photo privately; returns the path to attach.
  Future<String> uploadPhoto(Uint8List bytes) async => (await _client
          .uploadPrivateFile(bytes, 'support.jpg', 'support-attachments'))
      .path;
}
