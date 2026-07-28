import 'package:flutter/material.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../design_system/widgets/pd_empty_state.dart';
import '../../design_system/widgets/pd_section_header.dart';
import '../../design_system/widgets/pd_status_chip.dart';
import '../../design_system/widgets/pd_sync_banner.dart';
import '../../models/pd_transaction.dart';
import '../../state/pd_app_scope.dart';

class AdminWalletScreen extends StatelessWidget {
  const AdminWalletScreen({super.key});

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
    final List<PDTransaction> transactions = appState.transactions;

    final int customerPaymentRecords = _totalByType(
      transactions,
      PDTransaction.typeCustomerPayment,
    );

    final int commissionEarned = _totalByType(
      transactions,
      PDTransaction.typeAdminDriverCommission,
    );

    final int customerCommission = appState.orders.fold(
      0,
      (sum, order) => sum + order.adminCustomerCommission,
    );

    final int totalAdminEarning = customerCommission + commissionEarned;

    final int driverDepositAdded = _totalByType(
      transactions,
      PDTransaction.typeDriverDepositTopUp,
    );

    final int driverDirectEarnings = _totalByType(
      transactions,
      PDTransaction.typeDriverDirectEarning,
    );

    return Scaffold(
      appBar: const PDAppBar(
        title: 'Admin Wallet',
        subtitle: 'Customer 12% commission + Driver 8% deposit commission',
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

              _WalletHero(balance: totalAdminEarning),

              const SizedBox(height: PDSpacing.xl),

              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Admin Commission',
                      value: 'Rs. $commissionEarned',
                      icon: Icons.percent_rounded,
                    ),
                  ),
                  const SizedBox(width: PDSpacing.md),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Customer Comm.',
                      value: 'Rs. $customerCommission',
                      icon: Icons.payments_rounded,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: PDSpacing.md),

              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Customer Paid',
                      value: 'Rs. $customerPaymentRecords',
                      icon: Icons.payments_outlined,
                    ),
                  ),
                  const SizedBox(width: PDSpacing.md),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Driver Earning',
                      value: 'Rs. $driverDirectEarnings',
                      icon: Icons.local_shipping_rounded,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: PDSpacing.md),

              _InfoNotice(
                driverDepositAdded: driverDepositAdded,
                driverCommission: commissionEarned,
                customerCommission: customerCommission,
              ),

              const SizedBox(height: PDSpacing.xxl),

              const PDSectionHeader(
                title: 'Transaction Ledger',
                subtitle:
                    'Credit rows affect admin earning. Info rows are records only.',
              ),

              if (transactions.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: PDSpacing.lg),
                  child: PDEmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No Transactions',
                    message:
                        'Driver deposit cuts and customer payment records will appear here.',
                  ),
                )
              else
                ...transactions.map((transaction) {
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

class _WalletHero extends StatelessWidget {
  const _WalletHero({required this.balance});

  final int balance;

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
            'Rs. $balance',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: PDSpacing.xs),
          Text(
            'Admin total earning (customer + driver)',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                ),
          ),
        ],
      ),
    );
  }
}

class _InfoNotice extends StatelessWidget {
  const _InfoNotice({
    required this.driverDepositAdded,
    required this.driverCommission,
    required this.customerCommission,
  });

  final int driverDepositAdded;
  final int driverCommission;
  final int customerCommission;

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No Admin Payout System',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: PDSpacing.xs),
                  Text(
                    'Admin earns 12% from customer payment and 8% from driver gross. '
                    'The 8% driver commission is deducted from driver deposit when the driver accepts an order.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: PDColors.textSecondary,
                        ),
                  ),
                const SizedBox(height: PDSpacing.sm),
                  Text(
                    'Total admin earning: Customer Rs. $customerCommission + Driver Rs. $driverCommission = Rs. ${customerCommission + driverCommission}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: PDColors.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
              ],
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

class _LedgerCard extends StatelessWidget {
  const _LedgerCard({required this.transaction});

  final PDTransaction transaction;

  PDStatusType get _statusType {
    if (transaction.isCredit) return PDStatusType.success;
    if (transaction.isDebit) return PDStatusType.error;
    return PDStatusType.info;
  }

  String get _directionLabel {
    if (transaction.isCredit) return 'Admin Credit';
    if (transaction.isDebit) return 'Debit';
    return 'Record Only';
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
                label: _directionLabel,
                type: _statusType,
                icon: transaction.isCredit
                    ? Icons.arrow_downward_rounded
                    : transaction.isDebit
                        ? Icons.arrow_upward_rounded
                        : Icons.info_outline_rounded,
              ),
            ],
          ),
          const SizedBox(height: PDSpacing.md),
          _InfoRow(label: 'Amount', value: transaction.formattedAmount),
          _InfoRow(label: 'Type', value: transaction.typeLabel),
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
