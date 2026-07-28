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
import '../../models/pd_transaction.dart';
import '../../state/pd_app_scope.dart';

class DriverEarningsScreen extends StatelessWidget {
  const DriverEarningsScreen({super.key});

  int _totalByType(List<PDTransaction> transactions, String type) {
    return transactions.where((transaction) {
      return transaction.type == type;
    }).fold(0, (total, transaction) {
      return total + transaction.amount;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final String driverId = appState.currentUserId;

    final List<PDTankOrder> completedOrders = appState.completedDriverOrders;

    final List<PDTransaction> driverTransactions = appState.transactions.where(
      (transaction) {
        if (transaction.type == PDTransaction.typeDriverDepositTopUp) {
          return transaction.orderId.contains(driverId);
        }

        final PDTankOrder? order = appState.findOrderById(transaction.orderId);
        if (order == null) return false;

        return PDTankOrder.normalizePhone(order.driverPhone) == driverId;
      },
    ).toList();

    final int depositDeducted = _totalByType(
      driverTransactions,
      PDTransaction.typeDriverDepositDeduction,
    );

    final int directEarningRecords = _totalByType(
      driverTransactions,
      PDTransaction.typeDriverDirectEarning,
    );

    final int adminCommissionCuts = _totalByType(
      driverTransactions,
      PDTransaction.typeAdminDriverCommission,
    );

    return Scaffold(
      appBar: const PDAppBar(
        title: 'Earnings',
        subtitle: 'Your deposit, commission cuts and direct earnings',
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

              _DepositHero(
                amount: appState.userProfile?.driverDepositBalance ?? 0,
              ),

              const SizedBox(height: PDSpacing.xl),

              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Direct Earning',
                      value: 'Rs. $directEarningRecords',
                      icon: Icons.payments_rounded,
                    ),
                  ),
                  const SizedBox(width: PDSpacing.md),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Deposit Cut',
                      value: 'Rs. $depositDeducted',
                      icon: Icons.percent_rounded,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: PDSpacing.md),

              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Completed Jobs',
                      value: '${completedOrders.length}',
                      icon: Icons.done_all_rounded,
                    ),
                  ),
                  const SizedBox(width: PDSpacing.md),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Admin 2%',
                      value: 'Rs. $adminCommissionCuts',
                      icon: Icons.account_balance_wallet_rounded,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: PDSpacing.xl),

              const _DriverPaymentNotice(),

              const SizedBox(height: PDSpacing.xxl),

              const PDSectionHeader(
                title: 'Completed Delivery Earnings',
                subtitle:
                    'These are record-only earnings. Admin does not pay this amount from the app wallet.',
              ),

              if (completedOrders.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: PDSpacing.lg),
                  child: PDEmptyState(
                    icon: Icons.local_shipping_outlined,
                    title: 'No Completed Jobs Yet',
                    message:
                        'Completed deliveries and direct earning records will appear here.',
                  ),
                )
              else
                ...completedOrders.map((order) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: PDSpacing.md),
                    child: _CompletedOrderCard(order: order),
                  );
                }),

              const SizedBox(height: PDSpacing.xxl),

              const PDSectionHeader(
                title: 'Driver Ledger',
                subtitle:
                    'Deposit additions, 2% cuts and direct earning records.',
              ),

              if (driverTransactions.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: PDSpacing.lg),
                  child: PDEmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No Ledger Records',
                    message:
                        'Your deposit and delivery earning records will appear here.',
                  ),
                )
              else
                ...driverTransactions.map((transaction) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: PDSpacing.md),
                    child: _LedgerCard(transaction: transaction),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

class _DepositHero extends StatelessWidget {
  const _DepositHero({required this.amount});

  final int amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PDSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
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
            Icons.account_balance_wallet_rounded,
            color: Colors.white,
            size: 36,
          ),
          const SizedBox(height: PDSpacing.lg),
          Text(
            'Rs. $amount',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: PDSpacing.xs),
          Text(
            'Current driver deposit balance',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                ),
          ),
        ],
      ),
    );
  }
}

class _DriverPaymentNotice extends StatelessWidget {
  const _DriverPaymentNotice();

  @override
  Widget build(BuildContext context) {
    return PDCard(
      showShadow: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: PDColors.primary,
          ),
          const SizedBox(width: PDSpacing.md),
          Expanded(
            child: Text(
              'Customer payment belongs to the driver. Admin does not pay driver from admin wallet. When you accept an order, only 2% admin commission is deducted from your deposit.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: PDColors.textSecondary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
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
          Icon(icon, color: PDColors.primary, size: 28),
          const SizedBox(height: PDSpacing.sm),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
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

class _CompletedOrderCard extends StatelessWidget {
  const _CompletedOrderCard({required this.order});

  final PDTankOrder order;

  @override
  Widget build(BuildContext context) {
    return PDCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.done_all_rounded,
                color: PDColors.primary,
              ),
              const SizedBox(width: PDSpacing.sm),
              Expanded(
                child: Text(
                  order.id,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const PDStatusChip(
                label: 'Delivered',
                type: PDStatusType.success,
                icon: Icons.check_circle_rounded,
              ),
            ],
          ),
          const SizedBox(height: PDSpacing.md),
          _InfoRow(label: 'Customer Total', value: order.formattedCustomerTotal),
          _InfoRow(label: 'Driver Direct Earning', value: order.formattedDriverNetAmount),
          _InfoRow(
            label: 'Admin 2% Deposit Cut',
            value: order.formattedDriverAcceptanceCommission,
          ),
          _InfoRow(label: 'Delivered On', value: order.dateLabel),
        ],
      ),
    );
  }
}

class _LedgerCard extends StatelessWidget {
  const _LedgerCard({required this.transaction});

  final PDTransaction transaction;

  PDStatusType get _statusType {
    if (transaction.isAdminDriverCommission) return PDStatusType.success;
    if (transaction.isDriverDepositDeduction) return PDStatusType.warning;
    if (transaction.isDriverDirectEarning) return PDStatusType.info;
    return PDStatusType.info;
  }

  @override
  Widget build(BuildContext context) {
    return PDCard(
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
                  transaction.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              PDStatusChip(
                label: transaction.typeLabel,
                type: _statusType,
                icon: Icons.info_outline_rounded,
              ),
            ],
          ),
          const SizedBox(height: PDSpacing.md),
          _InfoRow(label: 'Amount', value: transaction.formattedAmount),
          _InfoRow(label: 'Order / Ref', value: transaction.orderId),
          _InfoRow(label: 'Date', value: transaction.dateLabel),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PDSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PDColors.textMuted,
                  ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PDColors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
