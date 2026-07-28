import 'package:flutter/material.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../design_system/widgets/pd_empty_state.dart';
import '../../design_system/widgets/pd_status_chip.dart';
import '../../design_system/widgets/pd_sync_banner.dart';
import '../../models/pd_tank_order.dart';
import '../../state/pd_app_scope.dart';
import '../products/products_screen.dart';
import '../tracking/order_tracking_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  PDStatusType _statusType(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return PDStatusType.success;
      case 'pending':
        return PDStatusType.warning;
      case 'cancelled':
        return PDStatusType.error;
      case 'on the way':
        return PDStatusType.warning;
      default:
        return PDStatusType.info;
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Icons.done_all_rounded;
      case 'pending':
        return Icons.schedule_rounded;
      case 'cancelled':
        return Icons.cancel_rounded;
      default:
        return Icons.local_shipping_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final orders = appState.customerOrders;
    final user = appState.user;

    return Scaffold(
      appBar: const PDAppBar(
        title: 'My Deliveries',
        subtitle: 'Only your own water tank orders',
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () {
            return PDAppScope.read(context).refreshFromFirebase();
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(PDSpacing.lg),
            children: [
              PDSyncBanner(
                isSyncing: appState.isSyncing,
                errorMessage: appState.syncError,
                onRetry: () {
                  PDAppScope.read(context).refreshFromFirebase();
                },
              ),
              PDCard(
                showShadow: false,
                child: Row(
                  children: [
                    const Icon(
                      Icons.account_circle_rounded,
                      color: PDColors.primary,
                      size: 34,
                    ),
                    const SizedBox(width: PDSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? 'Customer',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: PDSpacing.xxs),
                          Text(
                            'Phone: ${user?.phone ?? 'N/A'}',
                            style:
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: PDColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: PDSpacing.xxs),
                          Text(
                            'Customer ID: ${appState.currentUserId}',
                            style:
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: PDColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PDSpacing.lg),
              if (orders.isEmpty)
                PDEmptyState(
                  icon: Icons.local_shipping_outlined,
                  title: 'No Deliveries For This Account',
                  message:
                  'Only orders created by this customer phone number will appear here.',
                  buttonLabel: 'Book Tank',
                  onButtonPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ProductsScreen(),
                      ),
                    );
                  },
                )
              else
                ...orders.map(
                      (order) => Padding(
                    padding: const EdgeInsets.only(bottom: PDSpacing.md),
                    child: _OrderCard(
                      order: order,
                      statusType: _statusType(order.status),
                      statusIcon: _statusIcon(order.status),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.statusType,
    required this.statusIcon,
  });

  final PDTankOrder order;
  final PDStatusType statusType;
  final IconData statusIcon;

  @override
  Widget build(BuildContext context) {
    return PDCard(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OrderTrackingScreen(orderId: order.id),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.receipt_long_rounded,
                color: PDColors.primary,
              ),
              const SizedBox(width: PDSpacing.sm),
              Expanded(
                child: Text(
                  order.id,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              PDStatusChip(
                label: order.status,
                type: statusType,
                icon: statusIcon,
              ),
            ],
          ),
          const SizedBox(height: PDSpacing.md),
          Text(
            order.tankTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: PDSpacing.xs),
          Text(
            '${order.capacityLabel} • ${order.tankCount} tanker(s)',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: PDColors.textSecondary,
            ),
          ),
          const SizedBox(height: PDSpacing.xs),
          Text(
            'Customer Total: ${order.formattedCustomerTotal}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: PDColors.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: PDSpacing.md),
          _DetailLine(
            icon: Icons.person_outline_rounded,
            text: 'Customer: ${order.customerName}',
          ),
          const SizedBox(height: PDSpacing.xs),
          _DetailLine(
            icon: Icons.phone_outlined,
            text: 'Phone: ${order.customerPhone}',
          ),
          const SizedBox(height: PDSpacing.xs),
          _DetailLine(
            icon: Icons.badge_outlined,
            text: 'Customer ID: ${order.customerId}',
          ),
          const SizedBox(height: PDSpacing.xs),
          _DetailLine(
            icon: Icons.location_on_outlined,
            text: 'Drop-off: ${order.deliveryAddress}',
          ),
          const SizedBox(height: PDSpacing.xs),
          _DetailLine(
            icon: Icons.person_pin_circle_outlined,
            text: 'Driver: ${order.driverName}',
          ),
          const SizedBox(height: PDSpacing.md),
          Row(
            children: [
              const Icon(
                Icons.route_rounded,
                size: 18,
                color: PDColors.primary,
              ),
              const SizedBox(width: PDSpacing.xs),
              Text(
                'Tap to track delivery',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: PDColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: PDColors.textMuted,
        ),
        const SizedBox(width: PDSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: PDColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}