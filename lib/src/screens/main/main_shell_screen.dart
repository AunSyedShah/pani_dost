import 'package:flutter/material.dart';

import '../../design_system/widgets/pd_bottom_nav.dart';
import '../../state/pd_app_scope.dart';
import '../auth/login_screen.dart';
import '../home/home_screen.dart';
import '../orders/orders_screen.dart';
import '../products/products_screen.dart';
import '../profile/profile_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int currentIndex = 0;

  void _openTankPackages() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ProductsScreen(),
      ),
    );
  }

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
    final List<Widget> pages = [
      HomeScreen(
        onBookTank: _openTankPackages,
      ),
      const OrdersScreen(),
      ProfileScreen(
        onLogout: _logout,
      ),
    ];

    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: PDBottomNav(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }
}