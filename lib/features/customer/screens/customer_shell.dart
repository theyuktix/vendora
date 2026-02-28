import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class CustomerShell extends StatelessWidget {
  final Widget child;
  const CustomerShell({super.key, required this.child});

  int _index(String loc) {
    if (loc.startsWith('/customer/orders')) return 1;
    return 0;
  }

  bool _showBottomNav(String loc) {
    // Hide bottom nav for full-screen flows
    if (loc.startsWith('/customer/canteens')) return false;
    if (loc.startsWith('/customer/menu'))     return false;
    if (loc.startsWith('/customer/cart'))     return false;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    final showNav = _showBottomNav(loc);

    return Scaffold(
      body: child,
      bottomNavigationBar: showNav
          ? BottomNavigationBar(
        currentIndex: _index(loc),
        selectedItemColor: VendoraColors.coffeePrimary,
        unselectedItemColor: VendoraColors.brownTaupe,
        backgroundColor: VendoraColors.beige,
        onTap: (i) {
          if (i == 0) context.go('/customer');
          if (i == 1) context.go('/customer/orders');
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_rounded), label: 'My Orders'),
        ],
      )
          : null,
    );
  }
}