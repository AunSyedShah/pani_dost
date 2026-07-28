import 'package:flutter/material.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_radius.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_button.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../design_system/widgets/pd_section_header.dart';
import '../../design_system/widgets/pd_tank_package_card.dart';
import '../../state/pd_app_scope.dart';
import '../checkout/checkout_screen.dart';
import '../notifications/notifications_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onBookTank,
  });

  final VoidCallback onBookTank;

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final products = appState.tankPackages;
    final userName = appState.user?.name ?? 'Customer';

    final customerOrders = appState.customerOrders;

    final int myTotalSpend = customerOrders.fold(
      0,
          (total, order) => total + order.customerTotalAmount,
    );

    return Scaffold(
      appBar: PDAppBar(
        title: 'Hi, $userName',
        subtitle: 'Book a water tank delivery today',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: PDSpacing.md),
            child: _NotificationBell(
              unreadCount: appState.unreadNotificationCount,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(PDSpacing.lg),
          children: [
            Container(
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
                    Icons.local_shipping_rounded,
                    color: PDColors.white,
                    size: 44,
                  ),
                  const SizedBox(height: PDSpacing.lg),
                  Text(
                    'Water Tank\nDelivery Made Easy',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: PDColors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: PDSpacing.sm),
                  Text(
                    'Order a tanker for home, apartments, shops or commercial sites.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: PDColors.white.withOpacity(0.90),
                    ),
                  ),
                  const SizedBox(height: PDSpacing.lg),
                  PDButton(
                    label: 'Book Tank Now',
                    fullWidth: false,
                    variant: PDButtonVariant.secondary,
                    icon: const Icon(
                      Icons.add_shopping_cart_rounded,
                      size: 20,
                    ),
                    onPressed: onBookTank,
                  ),
                ],
              ),
            ),
            const SizedBox(height: PDSpacing.xxl),
            const PDSectionHeader(
              title: 'My Delivery Summary',
              subtitle: 'Only your own water tank orders are shown here.',
            ),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'My Orders',
                    value: '${customerOrders.length}',
                    icon: Icons.receipt_long_rounded,
                  ),
                ),
                const SizedBox(width: PDSpacing.md),
                Expanded(
                  child: _StatCard(
                    title: 'My Spend',
                    value: 'Rs. $myTotalSpend',
                    icon: Icons.account_balance_wallet_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: PDSpacing.xxl),
            const PDSectionHeader(
              title: 'Quick Actions',
              subtitle: 'Start a new tank delivery booking.',
            ),
            Row(
              children: [
                Expanded(
                  child: _QuickActionCard(
                    title: 'Book Tank',
                    icon: Icons.local_shipping_rounded,
                    onTap: onBookTank,
                  ),
                ),
                const SizedBox(width: PDSpacing.md),
                Expanded(
                  child: _QuickActionCard(
                    title: 'Notifications',
                    icon: Icons.notifications_rounded,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const NotificationsScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: PDSpacing.xxl),
            PDSectionHeader(
              title: 'Popular Tankers',
              subtitle: 'Choose the right water tank delivery.',
              actionLabel: 'View all',
              onActionTap: onBookTank,
            ),
            ...products.take(2).map(
                  (tankPackage) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: PDSpacing.md),
                  child: PDTankPackageCard(
                    title: tankPackage.title,
                    subtitle: tankPackage.subtitle,
                    capacity: tankPackage.capacityLabel,
                    price: tankPackage.formattedPrice,
                    icon: tankPackage.icon,
                    badge: tankPackage.badge,
                    deliveryLabel: tankPackage.estimatedDeliveryTime,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              CheckoutScreen(tankPackage: tankPackage),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell({
    required this.unreadCount,
    required this.onTap,
  });

  final int unreadCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const CircleAvatar(
            backgroundColor: PDColors.primaryLight,
            child: Icon(
              Icons.notifications_none_rounded,
              color: PDColors.primary,
            ),
          ),
          if (unreadCount > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                constraints: const BoxConstraints(
                  minWidth: 18,
                  minHeight: 18,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: const BoxDecoration(
                  color: PDColors.error,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    unreadCount > 9 ? '9+' : '$unreadCount',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: PDColors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return PDCard(
      showShadow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: PDColors.primary,
            size: 30,
          ),
          const SizedBox(height: PDSpacing.sm),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: PDColors.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: PDSpacing.xxs),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: PDColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PDCard(
      onTap: onTap,
      child: Column(
        children: [
          Icon(
            icon,
            color: PDColors.primary,
            size: 34,
          ),
          const SizedBox(height: PDSpacing.sm),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}