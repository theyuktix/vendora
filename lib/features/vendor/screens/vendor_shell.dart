import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class VendorShell extends StatelessWidget {
  final Widget child;
  const VendorShell({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    if (loc.startsWith('/vendor/orders'))    return 1;
    if (loc.startsWith('/vendor/menu'))      return 2;
    if (loc.startsWith('/vendor/analytics')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex(context),
        onTap: (i) {
          if (i == 0) context.go('/vendor');
          if (i == 1) context.go('/vendor/orders');
          if (i == 2) context.go('/vendor/menu');
          if (i == 3) context.go('/vendor/analytics');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded),           label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_rounded),   label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book_rounded),      label: 'Menu'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded),      label: 'Analytics'),
        ],
      ),
    );
  }
}