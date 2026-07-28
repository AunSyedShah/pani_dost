import 'package:flutter/material.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../state/pd_app_scope.dart';
import '../auth/login_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_live_tracking_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_pricing_screen.dart';
import 'admin_users_screen.dart';
import 'admin_wallet_screen.dart';

class AdminShellScreen extends StatefulWidget {
  const AdminShellScreen({super.key});

  @override
  State<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends State<AdminShellScreen> {
  int selectedIndex = 0;

  Future<void> _logout() async {
    final appState = PDAppScope.read(context);

    await appState.logout();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      AdminDashboardScreen(
        onLogout: _logout,
      ),
      const AdminOrdersScreen(),
      const AdminUsersScreen(),
      const AdminWalletScreen(),
      const AdminPricingScreen(),
      const AdminLiveTrackingScreen(),
    ];

    final appState = PDAppScope.watch(context);
    final pendingCount = appState.pendingPriceSuggestions.length;
    final liveDriverCount = appState.orders.where((o) {
      return o.hasDriverLocation && !o.isDelivered && !o.isCancelled;
    }).length;

    return Scaffold(
      body: screens[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        backgroundColor: PDColors.white,
        indicatorColor: PDColors.primaryLight,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Orders',
          ),
          const NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded),
            label: 'Users',
          ),
          const NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded),
            label: 'Wallet',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.attach_money_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.attach_money_rounded),
            ),
            label: 'Pricing',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: liveDriverCount > 0,
              label: Text('$liveDriverCount'),
              child: const Icon(Icons.map_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: liveDriverCount > 0,
              label: Text('$liveDriverCount'),
              child: const Icon(Icons.map_rounded),
            ),
            label: 'Tracking',
          ),
        ],
      ),
    );
  }
}