/// Support tickets (`/api/support/tickets`, docs/DISPATCH_PARCELS_SUPPORT.md).
///
/// The same API serves the customer, seller and rider apps; the server picks
/// the category list from the account's role and never sends internal notes.
class SupportCategory {
  const SupportCategory({required this.key, required this.label});

  final String key;
  final String label;

  factory SupportCategory.fromJson(Map<String, dynamic> json) =>
      SupportCategory(
        key: json['key'] as String? ?? 'other',
        label: json['label'] as String? ?? '',
      );
}

/// `open` (waiting for support) · `pending` (support replied) ·
/// `resolved` · `closed`.
enum SupportTicketStatus {
  open,
  pending,
  resolved,
  closed;

  static SupportTicketStatus parse(Object? value) => switch (value) {
        'pending' => pending,
        'resolved' => resolved,
        'closed' => closed,
        _ => open,
      };

  bool get isActive => this == open || this == pending;
}

class SupportMessage {
  const SupportMessage({
    required this.id,
    required this.fromMe,
    required this.body,
    this.authorName,
    this.attachments = const [],
    this.createdAt,
  });

  final int id;

  /// Written by this user; otherwise by support.
  final bool fromMe;
  final String body;

  /// Support agent's first name (null on the user's own messages).
  final String? authorName;

  /// Short-lived signed photo URLs.
  final List<String> attachments;
  final DateTime? createdAt;

  factory SupportMessage.fromJson(Map<String, dynamic> json) => SupportMessage(
        id: (json['id'] as num?)?.toInt() ?? 0,
        fromMe: json['author'] == 'me',
        body: json['body'] as String? ?? '',
        authorName: json['author_name'] as String?,
        attachments: (json['attachments'] as List? ?? const [])
            .whereType<String>()
            .where((url) => url.isNotEmpty)
            .toList(growable: false),
        createdAt:
            DateTime.tryParse(json['created_at'] as String? ?? '')?.toLocal(),
      );
}

class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.number,
    required this.subject,
    required this.category,
    required this.status,
    this.categoryLabel,
    this.statusLabel,
    this.orderId,
    this.orderNumber,
    this.parcelId,
    this.parcelNumber,
    this.unread = false,
    this.canReply = true,
    this.canClose = true,
    this.canReopen = false,
    this.lastMessageAt,
    this.createdAt,
    this.messages = const [],
  });

  final int id;
  final String number;
  final String subject;
  final String category;
  final String? categoryLabel;
  final SupportTicketStatus status;

  /// The server's wording for [status], in the user's language.
  final String? statusLabel;
  final int? orderId;
  final String? orderNumber;
  final int? parcelId;
  final String? parcelNumber;

  /// Support replied and the user hasn't opened it since.
  final bool unread;
  final bool canReply;
  final bool canClose;
  final bool canReopen;
  final DateTime? lastMessageAt;
  final DateTime? createdAt;

  /// Only on the detail endpoint.
  final List<SupportMessage> messages;

  /// What it's about, for the list: the order / parcel number, else the category.
  String get context => orderNumber ?? parcelNumber ?? categoryLabel ?? '';

  /// The latest message, for a one-line preview.
  SupportMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    final order = json['order'];
    final parcel = json['parcel'];
    DateTime? at(Object? value) =>
        DateTime.tryParse(value as String? ?? '')?.toLocal();
    return SupportTicket(
      id: (json['id'] as num?)?.toInt() ?? 0,
      number: json['number'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      category: json['category'] as String? ?? 'other',
      categoryLabel: json['category_label'] as String?,
      status: SupportTicketStatus.parse(json['status']),
      statusLabel: json['status_label'] as String?,
      orderId: order is Map ? (order['id'] as num?)?.toInt() : null,
      orderNumber: order is Map ? order['number'] as String? : null,
      parcelId: parcel is Map ? (parcel['id'] as num?)?.toInt() : null,
      parcelNumber: parcel is Map ? parcel['number'] as String? : null,
      unread: json['unread'] as bool? ?? false,
      canReply: json['can_reply'] as bool? ?? true,
      canClose: json['can_close'] as bool? ?? true,
      canReopen: json['can_reopen'] as bool? ?? false,
      lastMessageAt: at(json['last_message_at']),
      createdAt: at(json['created_at']),
      messages: (json['messages'] as List? ?? const [])
          .whereType<Map>()
          .map((m) => SupportMessage.fromJson(Map<String, dynamic>.from(m)))
          .toList(growable: false),
    );
  }
}

/// One page of tickets with Laravel-style meta.
class SupportTicketPage {
  const SupportTicketPage(
      {required this.tickets, required this.page, required this.lastPage});

  final List<SupportTicket> tickets;
  final int page;
  final int lastPage;

  bool get hasMore => page < lastPage;

  factory SupportTicketPage.fromJson(Map<String, dynamic> json,
      {int page = 1}) {
    final meta = json['meta'] is Map
        ? Map<String, dynamic>.from(json['meta'] as Map)
        : const <String, dynamic>{};
    return SupportTicketPage(
      tickets: (json['data'] as List? ?? const [])
          .whereType<Map>()
          .map((t) => SupportTicket.fromJson(Map<String, dynamic>.from(t)))
          .toList(growable: false),
      page: (meta['current_page'] as num?)?.toInt() ?? page,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? page,
    );
  }
}
