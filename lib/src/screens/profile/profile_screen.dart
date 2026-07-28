import 'package:flutter/material.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_button.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../design_system/widgets/pd_section_header.dart';
import '../../state/pd_app_scope.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.onLogout,
  });

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final user = appState.user;

    return Scaffold(
      appBar: const PDAppBar(
        title: 'Profile',
        subtitle: 'Manage account and marketplace data',
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(PDSpacing.lg),
          children: [
            PDCard(
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 34,
                    backgroundColor: PDColors.primaryLight,
                    child: Icon(
                      Icons.person_rounded,
                      color: PDColors.primary,
                      size: 38,
                    ),
                  ),
                  const SizedBox(width: PDSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Paani Dost Customer',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: PDSpacing.xxs),
                        Text(
                          user?.phone ?? '0300 0000000',
                          style:
                          Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: PDColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: PDSpacing.xxl),
            const PDSectionHeader(
              title: 'Marketplace Summary',
            ),
            PDCard(
              child: Column(
                children: [
                  _ProfileRow(
                    icon: Icons.local_shipping_outlined,
                    title: 'Total Deliveries',
                    value: '${appState.totalOrders}',
                  ),
                  const Divider(height: PDSpacing.xxl),
                  _ProfileRow(
                    icon: Icons.payments_outlined,
                    title: 'Customer Payments',
                    value: 'Rs. ${appState.totalCustomerPayments}',
                  ),
                  const Divider(height: PDSpacing.xxl),
                  _ProfileRow(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'Admin Total Earning',
                    value: 'Rs. ${appState.totalAdminEarning}',
                  ),
                  const Divider(height: PDSpacing.xxl),
                  _ProfileRow(
                    icon: Icons.person_pin_circle_outlined,
                    title: 'Driver Net Earning',
                    value: 'Rs. ${appState.totalDriverNetEarning}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: PDSpacing.xxl),
            const PDSectionHeader(
              title: 'Commission Rules',
            ),
            const PDCard(
              child: Column(
                children: [
                  _ProfileRow(
                    icon: Icons.percent_rounded,
                    title: 'Customer Commission',
                    value: '12% included in customer payment',
                  ),
                  Divider(height: PDSpacing.xxl),
                  _ProfileRow(
                    icon: Icons.percent_rounded,
                    title: 'Driver Commission',
                    value: '8% deducted from driver gross',
                  ),
                ],
              ),
            ),
            const SizedBox(height: PDSpacing.xxl),
            const PDSectionHeader(
              title: 'Support',
            ),
            const PDCard(
              child: Column(
                children: [
                  _ProfileRow(
                    icon: Icons.phone_outlined,
                    title: 'Call Support',
                    value: '+92 300 0000000',
                  ),
                  Divider(height: PDSpacing.xxl),
                  _ProfileRow(
                    icon: Icons.info_outline_rounded,
                    title: 'App Version',
                    value: '1.0.0',
                  ),
                ],
              ),
            ),
            const SizedBox(height: PDSpacing.xxl),
            PDButton(
              label: 'Logout',
              variant: PDButtonVariant.danger,
              icon: const Icon(Icons.logout_rounded, size: 20),
              onPressed: onLogout,
            ),
            const SizedBox(height: PDSpacing.md),
            PDButton(
              label: 'Clear Delivery History',
              variant: PDButtonVariant.outline,
              icon: const Icon(Icons.delete_outline_rounded, size: 20),
              onPressed: () async {
                await appState.clearOrderHistory();

                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Delivery history cleared.'),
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

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: PDColors.primary,
        ),
        const SizedBox(width: PDSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: PDSpacing.xxs),
              Text(
                value,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: PDColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const Icon(
          Icons.chevron_right_rounded,
          color: PDColors.textMuted,
        ),
      ],
    );
  }
}