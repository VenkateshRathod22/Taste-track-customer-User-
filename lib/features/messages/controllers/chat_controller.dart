import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/chat/chat_repository.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/realtime/models/realtime_models.dart';
import '../../../core/realtime/realtime_service.dart';
import '../models/chat_models.dart';

class ChatController extends GetxController {
  /// Matches the server-side limit on a chat message body.
  static const maxMessageLength = 2000;

  final messageController = TextEditingController();
  final messages = <ChatMessage>[].obs;
  final isLoading = true.obs;
  final isSending = false.obs;
  final error = ''.obs;
  final thread = Rxn<ChatThread>();

  /// Older history exists above the first loaded message (`before_id`).
  final hasMoreBefore = false.obs;
  final isLoadingOlder = false.obs;

  ChatRepository get _chat => Get.find<ChatRepository>();
  RealtimeService get _realtime => Get.find<RealtimeService>();
  SessionStore get _session => Get.find<SessionStore>();
  Timer? _poll;
  StreamSubscription<RealtimeEvent>? _events;
  String? _channel;

  /// Re-tunes polling whenever the socket drops or comes back — not only at
  /// load — so a connection lost mid-chat falls back to fast polling.
  Worker? _connectionWorker;

  /// Read once: `Get.parameters` follows whatever route is on top, so reading
  /// it later (e.g. from a poll while another screen is open) gives the wrong
  /// conversation.
  late final int? conversationId;
  late final int? routeOrderId;

  /// Before the thread loads, a chat opened by order id is a rider chat.
  ChatThreadType get type => thread.value?.type ?? ChatThreadType.rider;

  String counterpartName(AppLocalizations l10n) =>
      thread.value?.displayName(l10n) ?? type.label(l10n);

  String statusLine(AppLocalizations l10n) {
    final t = thread.value;
    if (t == null) return '';
    return t.orderTag(l10n);
  }

  String emptyPrompt(AppLocalizations l10n) => switch (type) {
        ChatThreadType.rider => l10n.chatSayHelloRider,
        ChatThreadType.doctor => l10n.chatSayHelloDoctor,
        ChatThreadType.store => l10n.chatSayHelloStore,
      };

  String composerHint(AppLocalizations l10n) => switch (type) {
        ChatThreadType.rider => l10n.chatHintRider,
        ChatThreadType.doctor => l10n.chatHintDoctor,
        ChatThreadType.store => l10n.chatHintStore,
      };

  /// One-tap replies that make sense for who is on the other end — "I'm at
  /// the gate" is for a rider, not a doctor.
  List<String> quickReplies(AppLocalizations l10n) => switch (type) {
        ChatThreadType.rider => [
            l10n.chatQrWhereAreYou,
            l10n.chatQrAtGate,
            l10n.chatQrCallMe,
            l10n.chatQrThanks,
          ],
        ChatThreadType.doctor => [
            l10n.chatQrDoctorHello,
            l10n.chatQrDoctorSymptoms,
            l10n.chatQrDoctorMedication,
            l10n.chatQrThanks,
          ],
        ChatThreadType.store => [
            l10n.chatQrStoreReady,
            l10n.chatQrStoreChange,
            l10n.chatQrThanks,
          ],
      };

  @override
  void onInit() {
    super.onInit();
    conversationId = int.tryParse(Get.parameters['conversationId'] ?? '');
    routeOrderId = _readRouteOrderId();
    load();
  }

  int? _readRouteOrderId() {
    final fromParams = int.tryParse(Get.parameters['orderId'] ?? '');
    if (fromParams != null) return fromParams;
    final args = Get.arguments;
    if (args is Map && args['orderId'] is int) return args['orderId'] as int;
    return null;
  }

  @override
  void onClose() {
    _connectionWorker?.dispose();
    _poll?.cancel();
    _detachRealtime();
    messageController.dispose();
    super.onClose();
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = '';

    try {
      final id = conversationId;
      ChatThreadPage page;

      if (id != null) {
        page = await _chat.fetchConversationPage(id);
      } else {
        final orderId = routeOrderId;
        if (orderId == null) {
          error.value = l10n.chatNotFound;
          return;
        }
        page = await _chat.openRiderChat(orderId);
      }

      final loaded = page.thread;
      thread.value = loaded;
      hasMoreBefore.value = page.hasMoreBefore;
      messages.assignAll(_withDayLabels(_dedupe(loaded.messages)));
      _attachRealtime(loaded.orderId);
      _syncPolling();
      _connectionWorker ??= ever<bool>(_realtime.isConnected, (connected) {
        _syncPolling();
        // Anything sent while the socket was down arrives via a catch-up.
        if (connected) unawaited(_refreshQuietly());
      });
    } on ApiException catch (e) {
      error.value = e.message;
    } catch (_) {
      error.value = l10n.common2NetworkError;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendMessage([String? text]) async {
    final fromComposer = text == null;
    final value = (text ?? messageController.text).trim();
    final id = thread.value?.id ?? conversationId;
    if (value.isEmpty || id == null || isSending.value) return;

    isSending.value = true;
    if (fromComposer) messageController.clear();

    // Optimistic bubble — replaced/confirmed once the server responds.
    final optimistic = ChatMessage(
      sender: ChatSender.me,
      text: value,
      createdAt: DateTime.now(),
      read: true,
    );
    messages.add(optimistic);

    try {
      final sent = await _chat.sendMessage(id, value);
      _confirmSent(optimistic, sent);

      final current = thread.value;
      if (current != null) {
        thread.value = current.copyWith(
          preview: sent.text,
          unreadCount: 0,
          previewFromMe: true,
          lastMessageAt: sent.createdAt,
        );
      }
    } catch (e) {
      messages.remove(optimistic);
      // Give the customer their words back rather than making them retype,
      // unless they have already started typing something new.
      if (fromComposer && messageController.text.trim().isEmpty) {
        messageController.text = value;
        messageController.selection =
            TextSelection.collapsed(offset: value.length);
      }
      final message = e is ApiException ? e.message : l10n.chatSendFailedBody;
      RapidToast.error(message, title: l10n.chatSendFailed);
    } finally {
      isSending.value = false;
    }
  }

  /// The realtime echo of our own message can arrive before the HTTP reply,
  /// so the confirmed copy may already be in the list: then the optimistic
  /// bubble just goes. Otherwise the optimistic bubble becomes the real one.
  void _confirmSent(ChatMessage optimistic, ChatMessage sent) {
    final alreadyThere =
        sent.id != null && messages.any((m) => m.id == sent.id);
    final index = messages.indexOf(optimistic);

    if (alreadyThere) {
      if (index >= 0) messages.removeAt(index);
      return;
    }
    if (index >= 0) {
      messages[index] = sent;
    } else {
      messages.add(sent);
    }
  }

  void _attachRealtime(int orderId) {
    final channel = RealtimeChannels.chat(orderId);
    if (_channel == channel) return;

    _detachRealtime();
    _channel = channel;
    _events = _realtime.subscribe(channel).listen(_onRealtimeEvent);
  }

  void _detachRealtime() {
    _events?.cancel();
    _events = null;

    final channel = _channel;
    _channel = null;
    if (channel != null) {
      unawaited(_realtime.unsubscribe(channel));
    }
  }

  void _onRealtimeEvent(RealtimeEvent event) {
    if (event.name != RealtimeEvents.chatMessage) return;

    // The channel is per order; only this conversation's messages belong
    // here (an order could carry more than one thread).
    final eventConversation = event.data['conversation_id'];
    final currentId = thread.value?.id ?? conversationId;
    if (eventConversation is int &&
        currentId != null &&
        eventConversation != currentId) {
      return;
    }

    final payload = event.data['message'];
    if (payload is! Map) return;

    final map = Map<String, dynamic>.from(payload);
    // Broadcasts don't include `mine` — compare against the signed-in user.
    final senderId = map['sender_id'] as int?;
    map['mine'] = senderId != null && senderId == _session.user?.id;
    _appendIfNew(ChatMessage.fromJson(map));

    final id = thread.value?.id;
    if (id != null) {
      unawaited(_chat.markRead(id));
    }
  }

  void _syncPolling() {
    _poll?.cancel();
    final live = _realtime.isConnected.value && _realtime.isEnabled;
    final interval =
        live ? const Duration(minutes: 2) : const Duration(seconds: 15);
    _poll = Timer.periodic(interval, (_) => _refreshQuietly());
  }

  Future<void> _refreshQuietly() async {
    final id = thread.value?.id ?? conversationId;
    if (id == null) return;

    try {
      final lastId = messages
          .map((m) => m.id)
          .whereType<int>()
          .fold<int>(0, (a, b) => a > b ? a : b);

      final loaded = await _chat.fetchConversation(
        id,
        afterId: lastId > 0 ? lastId : null,
      );

      if (loaded.messages.isEmpty) return;

      for (final message in loaded.messages) {
        _appendIfNew(message);
      }
    } catch (_) {
      // Poll failures stay silent — the next tick retries.
    }
  }

  /// Prepends the page of history above the oldest loaded message.
  Future<void> loadOlder() async {
    final id = thread.value?.id ?? conversationId;
    if (id == null || isLoadingOlder.value || !hasMoreBefore.value) return;

    final real = messages
        .where((m) => !m.isDayLabel && !m.isGap)
        .toList(growable: false);
    final oldest = real.map((m) => m.id).whereType<int>().fold<int?>(
        null, (min, value) => min == null || value < min ? value : min);
    if (oldest == null) return;

    isLoadingOlder.value = true;
    try {
      final page = await _chat.fetchConversationPage(id, beforeId: oldest);
      hasMoreBefore.value = page.hasMoreBefore;
      messages.assignAll(
          _withDayLabels(_dedupe([...page.thread.messages, ...real])));
    } catch (_) {
      // Leave what is shown; scrolling up again (or the button) retries.
    } finally {
      isLoadingOlder.value = false;
    }
  }

  /// Adds a server message unless it is already shown. Our own message coming
  /// back (echo or poll) while its optimistic bubble is still waiting for the
  /// HTTP reply takes that bubble's place instead of appearing twice.
  void _appendIfNew(ChatMessage message) {
    if (message.id != null && messages.any((m) => m.id == message.id)) return;

    if (message.sender == ChatSender.me) {
      final pending = messages.indexWhere((m) =>
          m.id == null &&
          !m.isDayLabel &&
          !m.isGap &&
          m.sender == ChatSender.me &&
          m.text == message.text);
      if (pending >= 0) {
        messages[pending] = message;
        return;
      }
    }

    messages.add(message);
  }

  List<ChatMessage> _dedupe(List<ChatMessage> source) {
    final seen = <int>{};
    return source
        .where((m) => m.id == null || seen.add(m.id!))
        .toList(growable: false);
  }

  List<ChatMessage> _withDayLabels(List<ChatMessage> source) {
    if (source.isEmpty) return source;

    final out = <ChatMessage>[];
    String? lastDay;

    for (final message in source) {
      final at = message.createdAt?.toLocal();
      if (at != null) {
        final day = _dayLabel(at);
        if (day != lastDay) {
          out.add(ChatMessage.dayLabel(day));
          lastDay = day;
        }
      }
      out.add(message);
    }

    return out;
  }

  String _dayLabel(DateTime at) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(at.year, at.month, at.day);

    if (day == today) return l10n.commonToday;
    if (day == today.subtract(const Duration(days: 1))) {
      return l10n.commonYesterday;
    }
    return DateFormat.yMMMd(Get.locale?.toLanguageTag()).format(at);
  }
}
