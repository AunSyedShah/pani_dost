import 'package:flutter/material.dart';

import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_button.dart';
import '../../design_system/widgets/pd_tank_package_card.dart';
import '../../models/pd_tank_package.dart';
import '../../state/pd_app_scope.dart';
import '../checkout/checkout_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  PDTankPackage? selectedPackage;

  @override
  void initState() {
    super.initState();

    final appState = PDAppScope.read(context);
    final packages = appState.tankPackages;

    if (packages.isNotEmpty) {
      selectedPackage = packages.length > 1 ? packages[1] : packages[0];
    }
  }

  void _openCheckout() {
    final package = selectedPackage;

    if (package == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(tankPackage: package),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final packages = appState.tankPackages;

    return Scaffold(
      appBar: const PDAppBar(
        title: 'Water Tankers',
        subtitle: 'Choose capacity and delivery type',
        showBackButton: true,
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(PDSpacing.lg),
          itemCount: packages.length,
          separatorBuilder: (_, __) => const SizedBox(height: PDSpacing.md),
          itemBuilder: (context, index) {
            final tankPackage = packages[index];

            return PDTankPackageCard(
              title: tankPackage.title,
              subtitle: tankPackage.subtitle,
              capacity: tankPackage.capacityLabel,
              price: tankPackage.formattedPrice,
              icon: tankPackage.icon,
              badge: tankPackage.badge,
              deliveryLabel: tankPackage.estimatedDeliveryTime,
              isSelected: selectedPackage?.id == tankPackage.id,
              onTap: () {
                setState(() {
                  selectedPackage = tankPackage;
                });
              },
            );
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(PDSpacing.lg),
          child: PDButton(
            label: selectedPackage == null
                ? 'Select a tanker'
                : 'Continue to Booking',
            icon: const Icon(Icons.arrow_forward_rounded, size: 20),
            onPressed: selectedPackage == null ? null : _openCheckout,
          ),
        ),
      ),
    );
  }
}