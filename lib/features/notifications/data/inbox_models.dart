import '../../../core/notifications/notification_target.dart';

/// One row of the customer's in-app inbox (`GET /api/notifications`,
/// docs/NOTIFICATIONS.md "Payload contract").
class InboxNotification {
  const InboxNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.isRead,
    this.orderId,
    this.orderNumber,
    this.prescriptionId,
    this.target,
    this.data = const {},
    this.createdAt,
  });

  final String id;
  final String kind;
  final String title;
  final String body;
  final bool isRead;
  final int? orderId;
  final String? orderNumber;
  final int? prescriptionId;

  /// Generic `{action, ref, params}` the row opens (null: nowhere).
  final Map<String, dynamic>? target;

  /// Every extra field the server sent (status, amount_label, reason…).
  final Map<String, dynamic> data;
  final DateTime? createdAt;

  InboxNotification markedRead() => InboxNotification(
        id: id,
        kind: kind,
        title: title,
        body: body,
        isRead: true,
        orderId: orderId,
        orderNumber: orderNumber,
        prescriptionId: prescriptionId,
        target: target,
        data: data,
        createdAt: createdAt,
      );

  /// A campaign's picture (`data.image`, an absolute http(s) URL), or null.
  String? get imageUrl {
    final raw = data['image']?.toString().trim() ?? '';
    final uri = Uri.tryParse(raw);
    if (raw.isEmpty || uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return null;
    }
    return (uri.scheme == 'https' || uri.scheme == 'http') ? raw : null;
  }

  /// Where tapping the row goes (same routing as the push).
  NotificationTarget toTarget() => NotificationTarget.fromData({
        'kind': kind,
        if (target != null) 'target': target,
        if (orderId != null) 'order_id': '$orderId',
        if (prescriptionId != null) 'prescription_id': '$prescriptionId',
      });

  factory InboxNotification.fromJson(Map<String, dynamic> json) {
    final orderId = json['order_id'];
    final prescriptionId = json['prescription_id'];
    final target = json['target'];
    final data = json['data'];
    return InboxNotification(
      id: '${json['id']}',
      kind: json['kind'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      isRead: json['is_read'] as bool? ?? false,
      orderId: orderId is int ? orderId : int.tryParse('${orderId ?? ''}'),
      orderNumber: json['order_number']?.toString(),
      prescriptionId: prescriptionId is int
          ? prescriptionId
          : int.tryParse('${prescriptionId ?? ''}'),
      target: target is Map ? Map<String, dynamic>.from(target) : null,
      data: data is Map ? Map<String, dynamic>.from(data) : const {},
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    );
  }
}
