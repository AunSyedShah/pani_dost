import 'package:flutter/material.dart';

class PDTankPackage {
  const PDTankPackage({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.capacityLabel,
    required this.basePrice,
    this.icon = Icons.water_drop_rounded,
    this.badge,
    this.estimatedDeliveryTime = 'Same day delivery',
    this.suggestedPrice,
    this.suggestedByDriverId,
    this.suggestedByDriverName,
    this.suggestedAtIso,
    this.status = 'approved',
  });

  final String id;
  final String title;
  final String subtitle;
  final String capacityLabel;
  final int basePrice;
  final IconData icon;
  final String? badge;
  final String estimatedDeliveryTime;

  final int? suggestedPrice;
  final String? suggestedByDriverId;
  final String? suggestedByDriverName;
  final String? suggestedAtIso;
  final String status;

  bool get hasPendingSuggestion =>
      status == 'pending' && suggestedPrice != null;

  int get effectivePrice => suggestedPrice ?? basePrice;

  String get formattedPrice => 'Rs. $basePrice';

  String get formattedSuggestedPrice =>
      suggestedPrice != null ? 'Rs. $suggestedPrice' : '';

  String get fullTitle => '$title • $capacityLabel';

  PDTankPackage copyWith({
    int? basePrice,
    int? suggestedPrice,
    String? suggestedByDriverId,
    String? suggestedByDriverName,
    String? suggestedAtIso,
    String? status,
  }) {
    return PDTankPackage(
      id: id,
      title: title,
      subtitle: subtitle,
      capacityLabel: capacityLabel,
      basePrice: basePrice ?? this.basePrice,
      icon: icon,
      badge: badge,
      estimatedDeliveryTime: estimatedDeliveryTime,
      suggestedPrice: suggestedPrice ?? this.suggestedPrice,
      suggestedByDriverId:
          suggestedByDriverId ?? this.suggestedByDriverId,
      suggestedByDriverName:
          suggestedByDriverName ?? this.suggestedByDriverName,
      suggestedAtIso: suggestedAtIso ?? this.suggestedAtIso,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'subtitle': subtitle,
      'capacityLabel': capacityLabel,
      'basePrice': basePrice,
      'estimatedDeliveryTime': estimatedDeliveryTime,
      'suggestedPrice': suggestedPrice,
      'suggestedByDriverId': suggestedByDriverId,
      'suggestedByDriverName': suggestedByDriverName,
      'suggestedAtIso': suggestedAtIso,
      'status': status,
    };
  }

  factory PDTankPackage.fromJson(
    String id,
    Map<String, dynamic> json,
  ) {
    return PDTankPackage(
      id: id,
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      capacityLabel: json['capacityLabel']?.toString() ?? '',
      basePrice: int.tryParse(json['basePrice']?.toString() ?? '') ?? 0,
      estimatedDeliveryTime:
          json['estimatedDeliveryTime']?.toString() ?? 'Same day delivery',
      suggestedPrice: int.tryParse(
        json['suggestedPrice']?.toString() ?? '',
      ),
      suggestedByDriverId: json['suggestedByDriverId']?.toString(),
      suggestedByDriverName: json['suggestedByDriverName']?.toString(),
      suggestedAtIso: json['suggestedAtIso']?.toString(),
      status: json['status']?.toString() ?? 'approved',
    );
  }
}
