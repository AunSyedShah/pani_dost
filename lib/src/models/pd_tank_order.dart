class PDTankOrder {
  const PDTankOrder({
    required this.id,
    required this.tankTitle,
    required this.capacityLabel,
    required this.tankCount,
    required this.customerTotalAmount,
    required this.status,
    required this.dateLabel,
    required this.pickupAddress,
    required this.deliveryAddress,
    required this.deliverySlot,
    required this.paymentMethod,
    this.customerName = 'Guest Customer',
    this.customerPhone = '',
    this.customerId = '',
    this.paymentStatus = paymentStatusPaid,
    this.paymentTxnRef,
    this.driverName = 'Not assigned',
    this.driverPhone = '',
    this.driverLatitude,
    this.driverLongitude,
    this.driverLocationUpdatedAtIso,
    this.customerLatitude,
    this.customerLongitude,
    this.createdAtIso,
  });

  final String id;
  final String tankTitle;
  final String capacityLabel;
  final int tankCount;
  final int customerTotalAmount;
  final String status;
  final String dateLabel;
  final String pickupAddress;
  final String deliveryAddress;
  final String deliverySlot;
  final String paymentMethod;

  final String customerName;
  final String customerPhone;
  final String customerId;

  final String paymentStatus;
  final String? paymentTxnRef;
  final String driverName;
  final String driverPhone;

  final double? driverLatitude;
  final double? driverLongitude;
  final String? driverLocationUpdatedAtIso;

  final double? customerLatitude;
  final double? customerLongitude;

  final String? createdAtIso;

  static const String statusPending = 'Pending';
  static const String statusAccepted = 'Accepted';
  static const String statusPickedUp = 'Picked up';
  static const String statusOnTheWay = 'On the way';
  static const String statusDelivered = 'Delivered';
  static const String statusCancelled = 'Cancelled';

  static const String paymentStatusPaid = 'Paid';
  static const String paymentStatusUnpaid = 'Unpaid';
  static const String paymentStatusRefunded = 'Refunded';

  static const double customerCommissionRate = 0.12;
  static const double driverAcceptanceCommissionRate = 0.08;

  String get formattedCustomerTotal => 'Rs. $customerTotalAmount';

  bool get isPending => status == statusPending;
  bool get isAccepted => status == statusAccepted;
  bool get isPickedUp => status == statusPickedUp;
  bool get isOnTheWay => status == statusOnTheWay;
  bool get isDelivered => status == statusDelivered;
  bool get isCancelled => status == statusCancelled;

  bool get isPaid => paymentStatus == paymentStatusPaid;

  bool get hasCustomerLocation {
    return customerLatitude != null && customerLongitude != null;
  }

  String get formattedCustomerLocation {
    if (!hasCustomerLocation) return 'Not available';

    final String latitude = customerLatitude!.toStringAsFixed(6);
    final String longitude = customerLongitude!.toStringAsFixed(6);

    return '$latitude, $longitude';
  }

  bool get hasDriverLocation {
    return driverLatitude != null && driverLongitude != null;
  }

  String get formattedDriverLocation {
    if (!hasDriverLocation) return 'Not shared yet';

    final String latitude = driverLatitude!.toStringAsFixed(6);
    final String longitude = driverLongitude!.toStringAsFixed(6);

    return '$latitude, $longitude';
  }

  String get openStreetMapUrl {
    if (!hasDriverLocation) return '';

    final String latitude = driverLatitude!.toStringAsFixed(6);
    final String longitude = driverLongitude!.toStringAsFixed(6);

    return 'https://www.openstreetmap.org/?mlat=$latitude&mlon=$longitude#map=16/$latitude/$longitude';
  }

  String get driverLocationUpdatedLabel {
    final String raw = driverLocationUpdatedAtIso ?? '';

    if (raw.trim().isEmpty) return 'Not updated yet';

    final DateTime? parsed = DateTime.tryParse(raw);

    if (parsed == null) return raw;

    final String hour = parsed.hour.toString().padLeft(2, '0');
    final String minute = parsed.minute.toString().padLeft(2, '0');

    return '${parsed.day}/${parsed.month}/${parsed.year}, $hour:$minute';
  }

  int get adminCustomerCommission {
    return (customerTotalAmount * customerCommissionRate).round();
  }

  int get driverGrossAmount {
    return customerTotalAmount - adminCustomerCommission;
  }

  int get adminDriverCommission {
    return (driverGrossAmount * driverAcceptanceCommissionRate).round();
  }

  int get driverNetAmount {
    return driverGrossAmount - adminDriverCommission;
  }

  int get adminTotalEarning {
    return adminCustomerCommission + adminDriverCommission;
  }

  String get formattedAdminCustomerCommission => 'Rs. $adminCustomerCommission';

  String get formattedDriverGrossAmount => 'Rs. $driverGrossAmount';

  String get formattedAdminDriverCommission => 'Rs. $adminDriverCommission';

  String get formattedDriverAcceptanceCommission =>
      'Rs. $adminDriverCommission';

  String get formattedDriverNetAmount => 'Rs. $driverNetAmount';

  String get formattedAdminTotalEarning => 'Rs. $adminTotalEarning';

  PDTankOrder copyWith({
    String? id,
    String? tankTitle,
    String? capacityLabel,
    int? tankCount,
    int? customerTotalAmount,
    String? status,
    String? dateLabel,
    String? pickupAddress,
    String? deliveryAddress,
    String? deliverySlot,
    String? paymentMethod,
    String? customerName,
    String? customerPhone,
    String? customerId,
    String? paymentStatus,
    String? paymentTxnRef,
    String? driverName,
    String? driverPhone,
    double? driverLatitude,
    double? driverLongitude,
    String? driverLocationUpdatedAtIso,
    double? customerLatitude,
    double? customerLongitude,
    String? createdAtIso,
  }) {
    return PDTankOrder(
      id: id ?? this.id,
      tankTitle: tankTitle ?? this.tankTitle,
      capacityLabel: capacityLabel ?? this.capacityLabel,
      tankCount: tankCount ?? this.tankCount,
      customerTotalAmount: customerTotalAmount ?? this.customerTotalAmount,
      status: status ?? this.status,
      dateLabel: dateLabel ?? this.dateLabel,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      deliverySlot: deliverySlot ?? this.deliverySlot,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerId: customerId ?? this.customerId,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentTxnRef: paymentTxnRef ?? this.paymentTxnRef,
      driverName: driverName ?? this.driverName,
      driverPhone: driverPhone ?? this.driverPhone,
      driverLatitude: driverLatitude ?? this.driverLatitude,
      driverLongitude: driverLongitude ?? this.driverLongitude,
      driverLocationUpdatedAtIso:
          driverLocationUpdatedAtIso ?? this.driverLocationUpdatedAtIso,
      customerLatitude: customerLatitude ?? this.customerLatitude,
      customerLongitude: customerLongitude ?? this.customerLongitude,
      createdAtIso: createdAtIso ?? this.createdAtIso,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tankTitle': tankTitle,
      'capacityLabel': capacityLabel,
      'tankCount': tankCount,
      'customerTotalAmount': customerTotalAmount,
      'status': status,
      'dateLabel': dateLabel,
      'pickupAddress': pickupAddress,
      'deliveryAddress': deliveryAddress,
      'deliverySlot': deliverySlot,
      'paymentMethod': paymentMethod,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerId': customerId,
      'paymentStatus': paymentStatus,
      'paymentTxnRef': paymentTxnRef,
      'driverName': driverName,
      'driverPhone': driverPhone,
      'driverLatitude': driverLatitude,
      'driverLongitude': driverLongitude,
      'driverLocationUpdatedAtIso': driverLocationUpdatedAtIso,
      'customerLatitude': customerLatitude,
      'customerLongitude': customerLongitude,
      'createdAtIso': createdAtIso,
    };
  }

  factory PDTankOrder.fromJson(Map<String, dynamic> json) {
    return PDTankOrder(
      id: json['id']?.toString() ?? '',
      tankTitle: json['tankTitle']?.toString() ?? '',
      capacityLabel: json['capacityLabel']?.toString() ?? '',
      tankCount: int.tryParse(json['tankCount']?.toString() ?? '') ?? 1,
      customerTotalAmount:
          int.tryParse(json['customerTotalAmount']?.toString() ?? '') ?? 0,
      status: json['status']?.toString() ?? statusPending,
      dateLabel: json['dateLabel']?.toString() ?? '',
      pickupAddress: json['pickupAddress']?.toString() ?? '',
      deliveryAddress: json['deliveryAddress']?.toString() ?? '',
      deliverySlot: json['deliverySlot']?.toString() ?? 'Today',
      paymentMethod: json['paymentMethod']?.toString() ?? 'Cash',
      customerName: json['customerName']?.toString() ?? 'Guest Customer',
      customerPhone: json['customerPhone']?.toString() ?? '',
      customerId: json['customerId']?.toString() ?? '',
      paymentStatus: json['paymentStatus']?.toString() ?? paymentStatusPaid,
      paymentTxnRef: json['paymentTxnRef']?.toString(),
      driverName: json['driverName']?.toString() ?? 'Not assigned',
      driverPhone: json['driverPhone']?.toString() ?? '',
      driverLatitude: _parseDouble(json['driverLatitude']),
      driverLongitude: _parseDouble(json['driverLongitude']),
      driverLocationUpdatedAtIso:
          json['driverLocationUpdatedAtIso']?.toString(),
      customerLatitude: _parseDouble(json['customerLatitude']),
      customerLongitude: _parseDouble(json['customerLongitude']),
      createdAtIso: json['createdAtIso']?.toString(),
    );
  }

  factory PDTankOrder.create({
    required String tankTitle,
    required String capacityLabel,
    required int tankCount,
    required int customerTotalAmount,
    required String pickupAddress,
    required String deliveryAddress,
    required String deliverySlot,
    required String paymentMethod,
    double? customerLatitude,
    double? customerLongitude,
    String customerName = 'Guest Customer',
    String customerPhone = '',
    String customerId = '',
  }) {
    final DateTime now = DateTime.now();

    return PDTankOrder(
      id: 'WT-${now.millisecondsSinceEpoch}',
      tankTitle: tankTitle,
      capacityLabel: capacityLabel,
      tankCount: tankCount,
      customerTotalAmount: customerTotalAmount,
      status: statusPending,
      dateLabel: _formatDateLabel(now),
      pickupAddress: pickupAddress.trim().isEmpty
          ? 'Supplier location not selected'
          : pickupAddress.trim(),
      deliveryAddress: deliveryAddress.trim().isEmpty
          ? 'No delivery address added'
          : deliveryAddress.trim(),
      deliverySlot: deliverySlot,
      paymentMethod: paymentMethod,
      customerName:
          customerName.trim().isEmpty ? 'Guest Customer' : customerName.trim(),
      customerPhone: customerPhone.trim(),
      customerId: customerId.trim(),
      paymentStatus: paymentMethod == 'Cash' ? paymentStatusPaid : paymentStatusUnpaid,
      driverName: 'Not assigned',
      driverPhone: '',
      customerLatitude: customerLatitude,
      customerLongitude: customerLongitude,
      createdAtIso: now.toIso8601String(),
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;

    if (value is double) return value;

    if (value is int) return value.toDouble();

    return double.tryParse(value.toString());
  }

  static String normalizePhone(String phone) {
    return phone.replaceAll(RegExp(r'[^0-9]'), '');
  }

  static String _formatDateLabel(DateTime dateTime) {
    final String hour = dateTime.hour.toString().padLeft(2, '0');
    final String minute = dateTime.minute.toString().padLeft(2, '0');

    return '${dateTime.day}/${dateTime.month}/${dateTime.year}, $hour:$minute';
  }
}
