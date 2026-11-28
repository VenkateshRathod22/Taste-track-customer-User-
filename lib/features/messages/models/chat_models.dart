import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/i18n/l10n.dart';

enum ChatSender { me, them }

/// Who the customer is talking to. Matches the backend's
/// `ChatConversationType` (`rider`, `seller`, `doctor`); the wording,
/// placeholders and quick replies on the chat screen follow it.
enum ChatThreadType {
  rider,
  store,
  doctor;

  static ChatThreadType parse(String? value) => switch (value) {
        'doctor' => ChatThreadType.doctor,
        'seller' || 'store' => ChatThreadType.store,
        _ => ChatThreadType.rider,
      };

  String label(AppLocalizations l10n) => switch (this) {
        ChatThreadType.rider => l10n.chatTypeRider,
        ChatThreadType.store => l10n.chatTypeStore,
        ChatThreadType.doctor => l10n.chatTypeDoctor,
      };
}

/// Current app locale for intl formatting (Arabic digits, AM/PM words…).
String? get _locale => Get.locale?.toLanguageTag();

class ChatCounterpart {
  const ChatCounterpart({
    required this.id,
    required this.name,
    this.phone,
    this.role = 'rider',
  });

  final int id;

  /// May be empty — the screens fall back to the thread type's label.
  final String name;
  final String? phone;
  final String role;

  factory ChatCounterpart.fromJson(Map<String, dynamic> json) {
    return ChatCounterpart(
      id: json['id'] as int? ?? 0,
      name: (json['name'] as String? ?? '').trim(),
      phone: json['phone'] as String?,
      role: json['role'] as String? ?? 'rider',
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.sender,
    required this.text,
    this.id,
    this.createdAt,
    this.read = false,
    this.isDayLabel = false,
    this.isGap = false,
    this.dayLabel,
  });

  factory ChatMessage.dayLabel(String label) {
    return ChatMessage(
      sender: ChatSender.them,
      text: '',
      isDayLabel: true,
      dayLabel: label,
    );
  }

  factory ChatMessage.gap() {
    return const ChatMessage(
      sender: ChatSender.them,
      text: '',
      isGap: true,
    );
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final mine = json['mine'] as bool? ?? false;
    final createdAt = DateTime.tryParse(json['created_at'] as String? ?? '');

    return ChatMessage(
      id: json['id'] as int?,
      sender: mine ? ChatSender.me : ChatSender.them,
      text: json['body'] as String? ?? '',
      createdAt: createdAt,
      read: mine,
    );
  }

  final int? id;
  final ChatSender sender;
  final String text;
  final DateTime? createdAt;
  final bool read;
  final bool isDayLabel;
  final bool isGap;
  final String? dayLabel;

  /// "7:45 PM" / "٧:٤٥ م" — formatted when shown, in the current locale.
  String get time {
    final at = createdAt;
    if (at == null) return '';
    return DateFormat.jm(_locale).format(at.toLocal());
  }
}

class ChatThread {
  const ChatThread({
    required this.id,
    required this.orderId,
    required this.counterpart,
    required this.preview,
    this.orderNumber,
    this.type = ChatThreadType.rider,
    this.unreadCount = 0,
    this.previewFromMe = false,
    this.lastMessageAt,
    this.messages = const [],
  });

  final int id;
  final int orderId;
  final String? orderNumber;
  final ChatThreadType type;
  final ChatCounterpart counterpart;
  final String preview;
  final int unreadCount;
  final bool previewFromMe;
  final DateTime? lastMessageAt;
  final List<ChatMessage> messages;

  /// The counterpart's name, or "Rider" / "Doctor" / "Store" when the server
  /// has none.
  String displayName(AppLocalizations l10n) =>
      counterpart.name.isNotEmpty ? counterpart.name : type.label(l10n);

  String orderTag(AppLocalizations l10n) {
    // A consultation hangs off an internal shell order; its number means
    // nothing to the customer.
    if (type == ChatThreadType.doctor) return l10n.chatConsultationTag;
    final number = orderNumber;
    if (number == null || number.isEmpty) return l10n.chatOrderTagId(orderId);
    return l10n.orderPlacedNumber(number);
  }

  /// "Now", "5m", "7:45 PM", "3d", or a short date — for the thread list.
  String timeLabel(AppLocalizations l10n) {
    final at = lastMessageAt;
    if (at == null) return '';
    final local = at.toLocal();
    final diff = DateTime.now().difference(local);

    if (diff.inMinutes < 1) return l10n.chatNow;
    if (diff.inHours < 1) return l10n.chatMinutesShort(diff.inMinutes);
    if (diff.inDays < 1) return DateFormat.jm(_locale).format(local);
    if (diff.inDays < 7) return l10n.chatDaysShort(diff.inDays);
    return DateFormat.MMMd(_locale).format(local);
  }

  ChatThread copyWith({
    String? preview,
    int? unreadCount,
    bool? previewFromMe,
    DateTime? lastMessageAt,
  }) {
    return ChatThread(
      id: id,
      orderId: orderId,
      orderNumber: orderNumber,
      type: type,
      counterpart: counterpart,
      preview: preview ?? this.preview,
      unreadCount: unreadCount ?? this.unreadCount,
      previewFromMe: previewFromMe ?? this.previewFromMe,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      messages: messages,
    );
  }

  factory ChatThread.fromJson(Map<String, dynamic> json) {
    final counterpartJson = json['counterpart'];
    final lastAt = DateTime.tryParse(json['last_message_at'] as String? ?? '');
    final messagesJson = json['messages'];

    return ChatThread(
      id: json['id'] as int? ?? 0,
      orderId: json['order_id'] as int? ?? 0,
      orderNumber: json['order_number']?.toString(),
      type: ChatThreadType.parse(json['type'] as String?),
      counterpart: counterpartJson is Map
          ? ChatCounterpart.fromJson(Map<String, dynamic>.from(counterpartJson))
          : const ChatCounterpart(id: 0, name: ''),
      preview: json['preview'] as String? ?? '',
      unreadCount: json['unread_count'] as int? ?? 0,
      lastMessageAt: lastAt,
      messages: messagesJson is List
          ? messagesJson
              .whereType<Map>()
              .map((m) => ChatMessage.fromJson(Map<String, dynamic>.from(m)))
              .toList(growable: false)
          : const [],
    );
  }
}
