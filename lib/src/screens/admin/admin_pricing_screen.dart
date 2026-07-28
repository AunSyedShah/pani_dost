import 'package:flutter/material.dart';

import '../../design_system/tokens/pd_colors.dart';
import 'admin_price_approvals_screen.dart';
import 'admin_price_management_screen.dart';

class AdminPricingScreen extends StatelessWidget {
  const AdminPricingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pricing'),
          bottom: const TabBar(
            labelColor: PDColors.primary,
            unselectedLabelColor: PDColors.textSecondary,
            indicatorColor: PDColors.primary,
            tabs: [
              Tab(text: 'All Prices'),
              Tab(text: 'Approvals'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            AdminPriceManagementScreen(),
            AdminPriceApprovalsScreen(),
          ],
        ),
      ),
    );
  }
}
