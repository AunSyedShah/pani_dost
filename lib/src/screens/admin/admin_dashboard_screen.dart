import 'package:flutter/material.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_radius.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_button.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../design_system/widgets/pd_section_header.dart';
import '../../state/pd_app_scope.dart';
import 'admin_commission_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({
    super.key,
    required this.onLogout,
  });

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final adminName = appState.user?.name ?? 'Admin';

    return Scaffold(
      appBar: PDAppBar(
        title: 'Hi, $adminName',
        subtitle: 'Paani Dost admin dashboard',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: PDSpacing.md),
            child: IconButton(
              onPressed: onLogout,
              icon: const Icon(Icons.logout_rounded),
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
                    Icons.admin_panel_settings_rounded,
                    color: PDColors.white,
                    size: 46,
                  ),
                  const SizedBox(height: PDSpacing.lg),
                  Text(
                    'Marketplace\nControl Center',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: PDColors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: PDSpacing.sm),
                  Text(
                    'Track orders, wallet balance, driver payouts and platform earnings.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: PDColors.white.withOpacity(0.90),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: PDSpacing.xxl),

            const PDSectionHeader(
              title: 'Orders Overview',
              subtitle: 'Live local marketplace order summary.',
            ),
            Row(
              children: [
                Expanded(
                  child: _AdminStatCard(
                    title: 'Total Orders',
                    value: '${appState.totalOrders}',
                    icon: Icons.receipt_long_rounded,
                  ),
                ),
                const SizedBox(width: PDSpacing.md),
                Expanded(
                  child: _AdminStatCard(
                    title: 'Pending',
                    value: '${appState.pendingOrders.length}',
                    icon: Icons.schedule_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: PDSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _AdminStatCard(
                    title: 'Active',
                    value: '${appState.activeOrders.length}',
                    icon: Icons.local_shipping_rounded,
                  ),
                ),
                const SizedBox(width: PDSpacing.md),
                Expanded(
                  child: _AdminStatCard(
                    title: 'Delivered',
                    value: '${appState.deliveredOrders.length}',
                    icon: Icons.done_all_rounded,
                  ),
                ),
              ],
            ),

            const SizedBox(height: PDSpacing.xxl),
            const PDSectionHeader(
              title: 'Wallet Summary',
              subtitle: 'Credits, debits and current admin wallet balance.',
            ),
            PDCard(
              child: Column(
                children: [
                  _MoneyRow(
                    label: 'Wallet Credits',
                    value: 'Rs. ${appState.adminWalletCredits}',
                  ),
                  _MoneyRow(
                    label: 'Wallet Debits',
                    value: 'Rs. ${appState.adminWalletDebits}',
                  ),
                  const Divider(height: PDSpacing.xxl),
                  _MoneyRow(
                    label: 'Wallet Balance',
                    value: 'Rs. ${appState.adminWalletBalance}',
                    isTotal: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: PDSpacing.xxl),
            const PDSectionHeader(
              title: 'Commission Summary',
              subtitle: '12% customer commission + 8% driver commission.',
            ),
            PDCard(
              child: Column(
                children: [
                  _MoneyRow(
                    label: 'Customer Payments',
                    value: 'Rs. ${appState.totalCustomerPayments}',
                  ),
                  _MoneyRow(
                    label: 'Admin 12% Customer Commission',
                    value: 'Rs. ${appState.totalAdminCustomerCommission}',
                  ),
                  _MoneyRow(
                    label: 'Admin 8% Driver Commission',
                    value: 'Rs. ${appState.totalAdminDriverCommission}',
                  ),
                  _MoneyRow(
                    label: 'Driver Net Payout',
                    value: 'Rs. ${appState.totalDriverNetEarning}',
                  ),
                  const Divider(height: PDSpacing.xxl),
                  _MoneyRow(
                    label: 'Admin Total Commission',
                    value: 'Rs. ${appState.totalAdminEarning}',
                    isTotal: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: PDSpacing.md),
            PDButton(
              label: 'Manage Commission Rates',
              icon: const Icon(Icons.percent_rounded, size: 20),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AdminCommissionScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: PDSpacing.xxl),
            PDButton(
              label: 'Clear All Local Orders & Transactions',
              variant: PDButtonVariant.danger,
              icon: const Icon(Icons.delete_outline_rounded, size: 20),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text('Clear Data?'),
                      content: const Text(
                        'This will remove all local orders and wallet transactions from this demo app.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: const Text('Clear'),
                        ),
                      ],
                    );
                  },
                );

                if (confirmed != true) return;

                await appState.clearOrderHistory();

                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All local data cleared.'),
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

class _AdminStatCard extends StatelessWidget {
  const _AdminStatCard({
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

class _MoneyRow extends StatelessWidget {
  const _MoneyRow({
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
                fontWeight: isTotal ? FontWeight.w800 : FontWeight.w400,
              ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: isTotal ? PDColors.primary : PDColors.textPrimary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}