class PDTransaction {
  const PDTransaction({
    required this.id,
    required this.orderId,
    required this.title,
    required this.type,
    required this.amount,
    required this.direction,
    required this.status,
    required this.dateLabel,
    this.createdAtIso,
  });

  final String id;
  final String orderId;
  final String title;
  final String type;
  final int amount;
  final String direction;
  final String status;
  final String dateLabel;
  final String? createdAtIso;

  static const String typeCustomerPayment = 'customer_payment';
  static const String typeAdminCustomerCommission = 'admin_customer_commission';
  static const String typeAdminDriverCommission = 'admin_driver_commission';
  // Kept for old data compatibility only. Admin does NOT pay this payout.
  static const String typeDriverNetPayout = 'driver_net_payout';
  static const String typeDriverDirectEarning = 'driver_direct_earning';

  static const String typeDriverDepositTopUp = 'driver_deposit_topup';
  static const String typeDriverDepositDeduction =
      'driver_deposit_deduction';

  static const String directionCredit = 'credit';
  static const String directionDebit = 'debit';
  static const String directionInfo = 'info';

  static const String statusCompleted = 'Completed';
  static const String statusPending = 'Pending';

  bool get isCredit => direction == directionCredit;
  bool get isDebit => direction == directionDebit;
  bool get isInfo => direction == directionInfo;

  bool get isCustomerPaymentRecord => type == typeCustomerPayment;
  bool get isAdminDriverCommission => type == typeAdminDriverCommission;
  bool get isDriverDepositTopUp => type == typeDriverDepositTopUp;
  bool get isDriverDepositDeduction => type == typeDriverDepositDeduction;
  bool get isDriverDirectEarning => type == typeDriverDirectEarning;

  String get formattedAmount => 'Rs. $amount';

  String get typeLabel {
    if (isCustomerPaymentRecord) return 'Customer Payment Record';
    if (isAdminDriverCommission) return 'Admin 2% Commission';
    if (isDriverDepositTopUp) return 'Driver Deposit Added';
    if (isDriverDepositDeduction) return 'Driver Deposit Deducted';
    if (isDriverDirectEarning) return 'Driver Direct Earning';
    return title;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'title': title,
      'type': type,
      'amount': amount,
      'direction': direction,
      'status': status,
      'dateLabel': dateLabel,
      'createdAtIso': createdAtIso,
    };
  }

  factory PDTransaction.fromJson(Map<String, dynamic> json) {
    return PDTransaction(
      id: json['id']?.toString() ?? '',
      orderId: json['orderId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      amount: int.tryParse(json['amount']?.toString() ?? '') ?? 0,
      direction: json['direction']?.toString() ?? directionCredit,
      status: json['status']?.toString() ?? statusCompleted,
      dateLabel: json['dateLabel']?.toString() ?? '',
      createdAtIso: json['createdAtIso']?.toString(),
    );
  }

  factory PDTransaction.create({
    required String orderId,
    required String title,
    required String type,
    required int amount,
    required String direction,
    String status = statusCompleted,
  }) {
    final DateTime now = DateTime.now();

    return PDTransaction(
      id: 'TX-${now.microsecondsSinceEpoch}',
      orderId: orderId,
      title: title,
      type: type,
      amount: amount,
      direction: direction,
      status: status,
      dateLabel: _formatDateLabel(now),
      createdAtIso: now.toIso8601String(),
    );
  }

  static String _formatDateLabel(DateTime dateTime) {
    final String hour = dateTime.hour.toString().padLeft(2, '0');
    final String minute = dateTime.minute.toString().padLeft(2, '0');

    return '${dateTime.day}/${dateTime.month}/${dateTime.year}, $hour:$minute';
  }
}
