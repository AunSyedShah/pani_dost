class PDCommissionConfig {
  const PDCommissionConfig({
    required this.customerCommissionRate,
    required this.driverCommissionRate,
  });

  final double customerCommissionRate;
  final double driverCommissionRate;

  int get customerRatePercent => (customerCommissionRate * 100).round();
  int get driverRatePercent => (driverCommissionRate * 100).round();

  Map<String, dynamic> toJson() {
    return {
      'customerCommissionRate': customerCommissionRate,
      'driverCommissionRate': driverCommissionRate,
    };
  }

  factory PDCommissionConfig.fromMap(Map<String, dynamic>? data) {
    if (data == null) return defaultConfig;

    return PDCommissionConfig(
      customerCommissionRate:
          (data['customerCommissionRate'] is double
                  ? data['customerCommissionRate']
                  : double.tryParse(
                      data['customerCommissionRate']?.toString() ?? ''))
              ?.clamp(0.0, 1.0) ??
          defaultConfig.customerCommissionRate,
      driverCommissionRate:
          (data['driverCommissionRate'] is double
                  ? data['driverCommissionRate']
                  : double.tryParse(
                      data['driverCommissionRate']?.toString() ?? ''))
              ?.clamp(0.0, 1.0) ??
          defaultConfig.driverCommissionRate,
    );
  }

  static const PDCommissionConfig defaultConfig = PDCommissionConfig(
    customerCommissionRate: 0.0,
    driverCommissionRate: 0.02,
  );
}
