import 'package:flutter/material.dart';

import '../design_system/tokens/pd_colors.dart';
import '../design_system/tokens/pd_radius.dart';
import '../design_system/tokens/pd_spacing.dart';
import '../design_system/widgets/pd_app_bar.dart';
import '../design_system/widgets/pd_bottom_nav.dart';
import '../design_system/widgets/pd_button.dart';
import '../design_system/widgets/pd_card.dart';
import '../design_system/widgets/pd_product_card.dart';
import '../design_system/widgets/pd_quantity_stepper.dart';
import '../design_system/widgets/pd_section_header.dart';
import '../design_system/widgets/pd_status_chip.dart';
import '../design_system/widgets/pd_text_field.dart';

class DesignSystemShowcaseScreen extends StatefulWidget {
  const DesignSystemShowcaseScreen({super.key});

  @override
  State<DesignSystemShowcaseScreen> createState() =>
      _DesignSystemShowcaseScreenState();
}

class _DesignSystemShowcaseScreenState
    extends State<DesignSystemShowcaseScreen> {
  int selectedNavIndex = 0;
  int quantity = 2;
  int selectedProductIndex = 0;

  final TextEditingController nameController =
  TextEditingController(text: 'Ali Khan');
  final TextEditingController phoneController =
  TextEditingController(text: '0300 1234567');
  final TextEditingController addressController =
  TextEditingController(text: 'House 12, Street 4, Lahore');

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PDAppBar(
        title: 'Paani Dost',
        subtitle: 'Phase 1 Design System',
      ),
      bottomNavigationBar: PDBottomNav(
        currentIndex: selectedNavIndex,
        onTap: (index) {
          setState(() {
            selectedNavIndex = index;
          });
        },
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(PDSpacing.lg),
          children: [
            _HeroPanel(),
            const SizedBox(height: PDSpacing.xxl),

            const PDSectionHeader(
              title: 'Buttons',
              subtitle: 'Primary, secondary, outline, ghost and danger states.',
            ),
            PDButton(
              label: 'Place Order',
              icon: const Icon(Icons.water_drop_rounded, size: 20),
              onPressed: () {},
            ),
            const SizedBox(height: PDSpacing.sm),
            PDButton(
              label: 'Track Delivery',
              variant: PDButtonVariant.secondary,
              icon: const Icon(Icons.delivery_dining_rounded, size: 20),
              onPressed: () {},
            ),
            const SizedBox(height: PDSpacing.sm),
            PDButton(
              label: 'View Details',
              variant: PDButtonVariant.outline,
              onPressed: () {},
            ),
            const SizedBox(height: PDSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: PDButton(
                    label: 'Cancel',
                    variant: PDButtonVariant.danger,
                    onPressed: () {},
                  ),
                ),
                const SizedBox(width: PDSpacing.sm),
                Expanded(
                  child: PDButton(
                    label: 'Help',
                    variant: PDButtonVariant.ghost,
                    onPressed: () {},
                  ),
                ),
              ],
            ),

            const SizedBox(height: PDSpacing.xxl),

            const PDSectionHeader(
              title: 'Inputs',
              subtitle: 'Reusable text fields for login, address and checkout.',
            ),
            PDTextField(
              label: 'Full Name',
              hint: 'Enter your name',
              controller: nameController,
              prefixIcon: const Icon(Icons.person_outline_rounded),
            ),
            const SizedBox(height: PDSpacing.md),
            PDTextField(
              label: 'Phone Number',
              hint: 'Enter your phone number',
              controller: phoneController,
              keyboardType: TextInputType.phone,
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
            const SizedBox(height: PDSpacing.md),
            PDTextField(
              label: 'Delivery Address',
              hint: 'Enter complete address',
              controller: addressController,
              maxLines: 3,
              prefixIcon: const Icon(Icons.location_on_outlined),
            ),

            const SizedBox(height: PDSpacing.xxl),

            const PDSectionHeader(
              title: 'Status Chips',
              subtitle: 'Order and delivery status labels.',
            ),
            Wrap(
              spacing: PDSpacing.sm,
              runSpacing: PDSpacing.sm,
              children: const [
                PDStatusChip(
                  label: 'Delivered',
                  type: PDStatusType.success,
                  icon: Icons.check_circle_rounded,
                ),
                PDStatusChip(
                  label: 'Pending',
                  type: PDStatusType.warning,
                  icon: Icons.schedule_rounded,
                ),
                PDStatusChip(
                  label: 'Cancelled',
                  type: PDStatusType.error,
                  icon: Icons.cancel_rounded,
                ),
                PDStatusChip(
                  label: 'On the way',
                  type: PDStatusType.info,
                  icon: Icons.delivery_dining_rounded,
                ),
              ],
            ),

            const SizedBox(height: PDSpacing.xxl),

            const PDSectionHeader(
              title: 'Product Cards',
              subtitle: 'Reusable cards for water bottles and packages.',
            ),
            PDProductCard(
              title: '19 Liter Bottle',
              subtitle: 'Best for homes and offices',
              price: 'Rs. 250',
              icon: Icons.water_drop_rounded,
              badge: 'Popular',
              isSelected: selectedProductIndex == 0,
              onTap: () {
                setState(() {
                  selectedProductIndex = 0;
                });
              },
            ),
            const SizedBox(height: PDSpacing.md),
            PDProductCard(
              title: '12 Liter Bottle',
              subtitle: 'Daily family usage',
              price: 'Rs. 180',
              icon: Icons.opacity_rounded,
              isSelected: selectedProductIndex == 1,
              onTap: () {
                setState(() {
                  selectedProductIndex = 1;
                });
              },
            ),
            const SizedBox(height: PDSpacing.md),
            PDProductCard(
              title: '500ml Carton',
              subtitle: 'Pack of 24 bottles',
              price: 'Rs. 900',
              icon: Icons.inventory_2_rounded,
              isSelected: selectedProductIndex == 2,
              onTap: () {
                setState(() {
                  selectedProductIndex = 2;
                });
              },
            ),

            const SizedBox(height: PDSpacing.xxl),

            const PDSectionHeader(
              title: 'Quantity Stepper',
              subtitle: 'Used during product ordering.',
            ),
            PDCard(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Select Quantity',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  PDQuantityStepper(
                    value: quantity,
                    onChanged: (newValue) {
                      setState(() {
                        quantity = newValue;
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: PDSpacing.xxl),

            const PDSectionHeader(
              title: 'Order Summary Card',
              subtitle: 'Checkout style reusable card.',
            ),
            PDCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Today’s Delivery',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: PDSpacing.sm),
                  _SummaryRow(
                    label: 'Product',
                    value: '19 Liter Bottle',
                  ),
                  _SummaryRow(
                    label: 'Quantity',
                    value: '$quantity bottles',
                  ),
                  const Divider(height: PDSpacing.xxl),
                  _SummaryRow(
                    label: 'Total',
                    value: 'Rs. ${quantity * 250}',
                    isTotal: true,
                  ),
                  const SizedBox(height: PDSpacing.lg),
                  PDButton(
                    label: 'Confirm Order',
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PDSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: PDRadius.radiusXl,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            PDColors.primary,
            PDColors.secondary,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.water_drop_rounded,
            size: 46,
            color: PDColors.white,
          ),
          const SizedBox(height: PDSpacing.lg),
          Text(
            'Clean Water,\nDelivered Fast.',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              color: PDColors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: PDSpacing.sm),
          Text(
            'A clean, simple and reusable design system for the Paani Dost customer app.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: PDColors.white.withOpacity(0.90),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PDSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: PDColors.textSecondary,
                fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: isTotal ? PDColors.primary : PDColors.textPrimary,
              fontWeight: isTotal ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}