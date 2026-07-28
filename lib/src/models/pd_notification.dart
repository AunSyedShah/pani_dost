class PDNotification {
  const PDNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.recipientRole,
    required this.recipientUserId,
    required this.orderId,
    required this.isRead,
    required this.createdAtIso,
  });

  final String id;
  final String title;
  final String message;
  final String type;
  final String recipientRole;
  final String recipientUserId;
  final String orderId;
  final bool isRead;
  final String createdAtIso;

  static const String roleCustomer = 'customer';
  static const String roleDriver = 'driver';
  static const String roleAdmin = 'admin';

  static const String typeNewOrder = 'new_order';
  static const String typeOrderAccepted = 'order_accepted';
  static const String typeOrderPickedUp = 'order_picked_up';
  static const String typeOrderOnTheWay = 'order_on_the_way';
  static const String typeOrderDelivered = 'order_delivered';
  static const String typeOrderCancelled = 'order_cancelled';
  static const String typeDriverApproved = 'driver_approved';

  bool get isForCustomer => recipientRole == roleCustomer;
  bool get isForDriver => recipientRole == roleDriver;
  bool get isForAdmin => recipientRole == roleAdmin;

  String get dateLabel {
    final DateTime? dateTime = DateTime.tryParse(createdAtIso);

    if (dateTime == null) {
      return createdAtIso;
    }

    final String hour = dateTime.hour.toString().padLeft(2, '0');
    final String minute = dateTime.minute.toString().padLeft(2, '0');

    return '${dateTime.day}/${dateTime.month}/${dateTime.year}, $hour:$minute';
  }

  PDNotification copyWith({
    String? id,
    String? title,
    String? message,
    String? type,
    String? recipientRole,
    String? recipientUserId,
    String? orderId,
    bool? isRead,
    String? createdAtIso,
  }) {
    return PDNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      recipientRole: recipientRole ?? this.recipientRole,
      recipientUserId: recipientUserId ?? this.recipientUserId,
      orderId: orderId ?? this.orderId,
      isRead: isRead ?? this.isRead,
      createdAtIso: createdAtIso ?? this.createdAtIso,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'type': type,
      'recipientRole': recipientRole,
      'recipientUserId': recipientUserId,
      'orderId': orderId,
      'isRead': isRead,
      'createdAtIso': createdAtIso,
    };
  }

  factory PDNotification.fromJson(Map<String, dynamic> json) {
    return PDNotification(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      recipientRole: json['recipientRole']?.toString() ?? '',
      recipientUserId: json['recipientUserId']?.toString() ?? '',
      orderId: json['orderId']?.toString() ?? '',
      isRead: json['isRead'] == true,
      createdAtIso: json['createdAtIso']?.toString() ?? '',
    );
  }

  factory PDNotification.create({
    required String title,
    required String message,
    required String type,
    required String recipientRole,
    required String recipientUserId,
    required String orderId,
  }) {
    final DateTime now = DateTime.now();

    return PDNotification(
      id: 'NT-${now.microsecondsSinceEpoch}',
      title: title,
      message: message,
      type: type,
      recipientRole: recipientRole,
      recipientUserId: recipientUserId,
      orderId: orderId,
      isRead: false,
      createdAtIso: now.toIso8601String(),
    );
  }
}