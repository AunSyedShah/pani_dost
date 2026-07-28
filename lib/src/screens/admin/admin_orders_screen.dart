import 'package:flutter/material.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../design_system/widgets/pd_empty_state.dart';
import '../../design_system/widgets/pd_status_chip.dart';
import '../../state/pd_app_scope.dart';
import 'admin_order_detail_screen.dart';

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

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
    final orders = appState.orders;

    return Scaffold(
      appBar: const PDAppBar(
        title: 'All Orders',
        subtitle: 'Manage customer tanker bookings',
      ),
      body: SafeArea(
        child: orders.isEmpty
            ? const Padding(
          padding: EdgeInsets.all(PDSpacing.lg),
          child: PDEmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No Orders Yet',
            message:
            'Customer water tank bookings will appear here for admin management.',
          ),
        )
            : ListView.separated(
          padding: const EdgeInsets.all(PDSpacing.lg),
          itemCount: orders.length,
          separatorBuilder: (_, __) =>
          const SizedBox(height: PDSpacing.md),
          itemBuilder: (context, index) {
            final order = orders[index];

            return PDCard(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        AdminOrderDetailScreen(orderId: order.id),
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
                        type: _statusType(order.status),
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
                    style:
                    Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: PDColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: PDSpacing.xs),
                  Text(
                    'Customer Total: ${order.formattedCustomerTotal}',
                    style:
                    Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: PDColors.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: PDSpacing.sm),
                  Text(
                    'Driver: ${order.driverName}',
                    style:
                    Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: PDColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: PDSpacing.xs),
                  Text(
                    'Admin Earning: ${order.formattedAdminTotalEarning}',
                    style:
                    Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: PDColors.textSecondary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}