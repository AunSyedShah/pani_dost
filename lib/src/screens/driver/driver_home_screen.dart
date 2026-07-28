import 'package:flutter/material.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../design_system/widgets/pd_empty_state.dart';
import '../../design_system/widgets/pd_section_header.dart';
import '../../design_system/widgets/pd_status_chip.dart';
import '../../design_system/widgets/pd_sync_banner.dart';
import '../../models/pd_tank_order.dart';
import '../../state/pd_app_scope.dart';
import 'driver_delivery_detail_screen.dart';

class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final driverName = appState.user?.name ?? 'Driver';
    final activeOrders = appState.activeDriverOrders;
    final pendingOrders = appState.pendingOrders;

    return Scaffold(
      appBar: PDAppBar(
        title: 'Hi, $driverName',
        subtitle: 'Accept and manage tank delivery jobs',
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
              Row(
                children: [
                  Expanded(
                    child: _DriverStatCard(
                      title: 'Available',
                      value: '${pendingOrders.length}',
                      icon: Icons.assignment_outlined,
                    ),
                  ),
                  const SizedBox(width: PDSpacing.md),
                  Expanded(
                    child: _DriverStatCard(
                      title: 'Active',
                      value: '${activeOrders.length}',
                      icon: Icons.local_shipping_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: PDSpacing.xxl),
              if (activeOrders.isNotEmpty) ...[
                const PDSectionHeader(
                  title: 'My Active Deliveries',
                  subtitle: 'Jobs accepted by you.',
                ),
                ...activeOrders.map(
                      (order) => Padding(
                    padding: const EdgeInsets.only(bottom: PDSpacing.md),
                    child: _DriverOrderCard(
                      order: order,
                      statusType: _statusType(order.status),
                    ),
                  ),
                ),
                const SizedBox(height: PDSpacing.xxl),
              ],
              const PDSectionHeader(
                title: 'Available Jobs',
                subtitle: 'Pending customer bookings waiting for a driver.',
              ),
              if (pendingOrders.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: PDSpacing.lg),
                  child: PDEmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'No Available Jobs',
                    message:
                    'New customer water tank bookings will appear here automatically.',
                  ),
                )
              else
                ...pendingOrders.map(
                      (order) => Padding(
                    padding: const EdgeInsets.only(bottom: PDSpacing.md),
                    child: _DriverOrderCard(
                      order: order,
                      statusType: _statusType(order.status),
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

class _DriverStatCard extends StatelessWidget {
  const _DriverStatCard({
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

class _DriverOrderCard extends StatelessWidget {
  const _DriverOrderCard({
    required this.order,
    required this.statusType,
  });

  final PDTankOrder order;
  final PDStatusType statusType;

  @override
  Widget build(BuildContext context) {
    return PDCard(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DriverDeliveryDetailScreen(orderId: order.id),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.local_shipping_rounded,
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
                icon: Icons.circle_rounded,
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
          const SizedBox(height: PDSpacing.sm),
          Text(
            'Driver Net: ${order.formattedDriverNetAmount}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: PDColors.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: PDSpacing.sm),
          Text(
            'Drop-off: ${order.deliveryAddress}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: PDColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}