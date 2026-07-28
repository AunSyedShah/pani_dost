import 'package:flutter/material.dart';

import '../models/pd_tank_package.dart';

class PDDemoData {
  PDDemoData._();

  static const List<PDTankPackage> tankPackages = [
    PDTankPackage(
      id: 'tank_1250',
      title: 'Single Water Tanker',
      subtitle: 'Suitable for small homes and urgent water needs',
      capacityLabel: '1,250 Gallons',
      basePrice: 6000,
      icon: Icons.water_drop_rounded,
      badge: 'Quick',
      estimatedDeliveryTime: 'Same day delivery',
    ),
    PDTankPackage(
      id: 'tank_2600',
      title: 'Double Water Tanker',
      subtitle: 'Best for homes and regular supply',
      capacityLabel: '2,600 Gallons',
      basePrice: 8000,
      icon: Icons.local_shipping_rounded,
      badge: 'Popular',
      estimatedDeliveryTime: 'Same day delivery',
    ),
    PDTankPackage(
      id: 'tank_3300',
      title: 'Triple Water Tanker',
      subtitle: 'For large houses and buildings',
      capacityLabel: '3,300 Gallons',
      basePrice: 12000,
      icon: Icons.fire_truck_rounded,
      badge: 'Family',
      estimatedDeliveryTime: 'Scheduled delivery',
    ),
    PDTankPackage(
      id: 'tank_4000',
      title: 'Large Water Tanker',
      subtitle: 'For large buildings and commercial usage',
      capacityLabel: '4,000 Gallons',
      basePrice: 14500,
      icon: Icons.precision_manufacturing_rounded,
      estimatedDeliveryTime: 'Scheduled delivery',
    ),
    PDTankPackage(
      id: 'tank_6000',
      title: 'Extra Large Tanker',
      subtitle: 'For construction sites and bulk delivery',
      capacityLabel: '6,000 Gallons',
      basePrice: 18000,
      icon: Icons.fire_truck_rounded,
      badge: 'Commercial',
      estimatedDeliveryTime: 'Pre-booking required',
    ),
    PDTankPackage(
      id: 'tank_8000',
      title: 'Industrial Tanker',
      subtitle: 'For factories and large-scale water supply',
      capacityLabel: '8,000 Gallons',
      basePrice: 22000,
      icon: Icons.precision_manufacturing_rounded,
      badge: 'Bulk',
      estimatedDeliveryTime: 'Pre-booking required',
    ),
  ];

  static const List<String> pickupLocations = [
    'Supplier Hub, Lahore',
    'Water Depot, Gulberg',
    'Main Tanker Yard, Johar Town',
    'Commercial Water Station, Ring Road',
  ];

  static const List<String> deliverySlots = [
    'Today',
    'Tomorrow',
    'Schedule Later',
  ];

  static const List<String> paymentMethods = [
    'Cash',
    'JazzCash',
    'EasyPaisa',
    'Bank Transfer',
  ];
}
