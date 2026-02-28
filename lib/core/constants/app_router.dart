import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/admin/screens/admin_dashboard_screen.dart';
import '../../features/admin/screens/colleges_screen.dart';
import '../../features/admin/screens/canteens_screen.dart';
import '../../features/admin/screens/vendors_screen.dart';
import '../../features/admin/screens/super_menu_screen.dart';
import '../../features/vendor/screens/vendor_shell.dart';
import '../../features/vendor/screens/vendor_dashboard_screen.dart';
import '../../features/vendor/screens/vendor_menu_screen.dart';
import '../../features/vendor/screens/vendor_orders_screen.dart';
import '../../features/vendor/screens/vendor_analytics_screen.dart';
import '../../features/customer/screens/customer_shell.dart';
import '../../features/customer/screens/customer_home_screen.dart';
import '../../features/customer/screens/customer_canteens_screen.dart';
import '../../features/customer/screens/customer_menu_screen.dart';
import '../../features/customer/screens/customer_cart_screen.dart';
import '../../features/customer/screens/customer_orders_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isAuth    = authState.valueOrNull != null;
      final isLoading = authState.isLoading;
      final path      = state.matchedLocation;
      if (isLoading) return '/splash';
      final publicPaths = ['/splash', '/login', '/register'];
      if (!isAuth && !publicPaths.contains(path)) return '/login';
      return null;
    },
    routes: [
      GoRoute(path: '/splash',   builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login',    builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),

      // Admin
      GoRoute(
        path: '/admin',
        builder: (_, __) => const AdminDashboardScreen(),
        routes: [
          GoRoute(path: 'colleges',      builder: (_, __) => const CollegesScreen()),
          GoRoute(path: 'canteens/:cid', builder: (_, s)  => CanteensScreen(collegeId: s.pathParameters['cid']!)),
          GoRoute(path: 'vendors',       builder: (_, __) => const VendorsScreen()),
          GoRoute(path: 'super-menu',    builder: (_, __) => const SuperMenuScreen()),
        ],
      ),

      // Vendor shell
      ShellRoute(
        builder: (_, __, child) => VendorShell(child: child),
        routes: [
          GoRoute(path: '/vendor',           builder: (_, __) => const VendorDashboardScreen()),
          GoRoute(path: '/vendor/orders',    builder: (_, __) => const VendorOrdersScreen()),
          GoRoute(path: '/vendor/menu',      builder: (_, __) => const VendorMenuScreen()),
          GoRoute(path: '/vendor/analytics', builder: (_, __) => const VendorAnalyticsScreen()),
        ],
      ),

      // Customer shell — ALL customer screens inside so push/pop works correctly
      ShellRoute(
        builder: (_, __, child) => CustomerShell(child: child),
        routes: [
          GoRoute(path: '/customer',        builder: (_, __) => const CustomerHomeScreen()),
          GoRoute(path: '/customer/orders', builder: (_, __) => const CustomerOrdersScreen()),
          GoRoute(
            path: '/customer/canteens/:collegeId',
            builder: (_, s) => CustomerCanteensScreen(
              collegeId:   s.pathParameters['collegeId']!,
              collegeName: s.uri.queryParameters['name'] ?? '',
            ),
          ),
          GoRoute(
            path: '/customer/menu/:vendorUid',
            builder: (_, s) => CustomerMenuScreen(
              vendorUid:   s.pathParameters['vendorUid']!,
              canteenName: s.uri.queryParameters['canteen'] ?? '',
            ),
          ),
          GoRoute(
            path: '/customer/cart',
            builder: (_, __) => const CustomerCartScreen(),
          ),
        ],
      ),
    ],
  );
});