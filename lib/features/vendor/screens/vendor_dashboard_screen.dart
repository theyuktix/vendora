import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/shared_widgets.dart';

class VendorDashboardScreen extends ConsumerWidget {
  const VendorDashboardScreen({super.key});

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.read(authServiceProvider).currentUser?.uid ?? '';
    final fs  = ref.read(firestoreServiceProvider);

    return Scaffold(
      backgroundColor: VendoraColors.creamBg,
      appBar: AppBar(
        backgroundColor: VendoraColors.brownDark,
        automaticallyImplyLeading: false,
        title: Text('Vendora', style: GoogleFonts.playfairDisplay(
            color: VendoraColors.beige, fontWeight: FontWeight.bold, fontSize: 20)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: VendoraColors.beige),
            onPressed: () async {
              await ref.read(authServiceProvider).signOut();
              context.go('/login');
            },
          ),
        ],
      ),
      body: FutureBuilder<VendorModel?>(
        future: fs.getVendor(uid),
        builder: (_, vendorSnap) {
          final vendor = vendorSnap.data;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Greeting banner ──────────────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [VendoraColors.brownDark, VendoraColors.mocaBrown],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: VendoraColors.coffeePrimary.withOpacity(0.4),
                      child: Text(
                        vendor?.name.isNotEmpty == true ? vendor!.name[0] : 'V',
                        style: const TextStyle(
                            color: VendoraColors.beige,
                            fontSize: 22,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_greeting, style: GoogleFonts.lato(
                            color: VendoraColors.brownTaupe, fontSize: 12)),
                        Text(vendor?.name ?? 'Vendor', style: GoogleFonts.playfairDisplay(
                            color: VendoraColors.beige,
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                      ],
                    )),
                    // Pending orders bell
                    StreamBuilder<List<OrderModel>>(
                      stream: fs.watchVendorOrders(uid),
                      builder: (_, os) {
                        final pending = (os.data ?? [])
                            .where((o) => o.status == OrderStatus.pending).length;
                        return Stack(children: [
                          IconButton(
                            icon: const Icon(Icons.notifications_rounded,
                                color: VendoraColors.beige),
                            onPressed: () => context.go('/vendor/orders'),
                          ),
                          if (pending > 0)
                            Positioned(
                              right: 8, top: 8,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                    color: VendoraColors.error,
                                    shape: BoxShape.circle),
                                child: Text('$pending',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ),
                        ]);
                      },
                    ),
                  ]),
                ).animate().fadeIn().slideY(begin: -0.1),

                const SizedBox(height: 16),

                // ── Canteen status toggle ────────────────────────────────────
                if (vendor != null)
                  StreamBuilder<CanteenModel?>(
                    stream: fs.watchCanteen(vendor.canteenId),
                    builder: (_, snap) {
                      final canteen   = snap.data;
                      final isOnline  = canteen?.isActive ?? false;
                      final isLoading = !snap.hasData;

                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 14),
                        decoration: BoxDecoration(
                          color: isOnline
                              ? VendoraColors.success.withOpacity(0.1)
                              : VendoraColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isOnline
                                ? VendoraColors.success.withOpacity(0.4)
                                : VendoraColors.error.withOpacity(0.4),
                          ),
                        ),
                        child: Row(children: [
                          Container(
                            width: 10, height: 10,
                            decoration: BoxDecoration(
                              color: isOnline
                                  ? VendoraColors.success
                                  : VendoraColors.error,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                canteen?.name ?? 'Your Canteen',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                isOnline ? 'Open — accepting orders' : 'Closed — not accepting orders',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: isOnline
                                      ? VendoraColors.success
                                      : VendoraColors.error,
                                ),
                              ),
                            ],
                          )),
                          if (isLoading)
                            const SizedBox(
                              width: 24, height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          else
                            Switch(
                              value: isOnline,
                              activeColor: VendoraColors.success,
                              inactiveThumbColor: VendoraColors.error,
                              onChanged: (val) async {
                                await fs.updateCanteenStatus(
                                    vendor.canteenId, val);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(val
                                          ? 'Canteen is now Open'
                                          : 'Canteen is now Closed'),
                                    ),
                                  );
                                }
                              },
                            ),
                        ]),
                      ).animate(delay: 100.ms).fadeIn();
                    },
                  ),

                const SizedBox(height: 16),

                // ── Stats row ────────────────────────────────────────────────
                StreamBuilder<List<OrderModel>>(
                  stream: fs.watchVendorOrders(uid),
                  builder: (_, os) {
                    final orders    = os.data ?? [];
                    final pending   = orders.where((o) => o.status == OrderStatus.pending).length;
                    final completed = orders.where((o) => o.status == OrderStatus.completed).length;
                    final revenue   = orders
                        .where((o) => o.status == OrderStatus.completed)
                        .fold(0.0, (s, o) => s + o.totalAmount);
                    return Row(children: [
                      _StatChip(label: 'Pending',   value: '$pending',
                          color: VendoraColors.warning),
                      const SizedBox(width: 8),
                      _StatChip(label: 'Completed', value: '$completed',
                          color: VendoraColors.success),
                      const SizedBox(width: 8),
                      _StatChip(label: 'Revenue',
                          value: '₹${revenue.toStringAsFixed(0)}',
                          color: VendoraColors.info),
                    ]).animate(delay: 150.ms).fadeIn();
                  },
                ),

                const SizedBox(height: 24),

                Text('Quick Actions', style: Theme.of(context).textTheme.titleLarge)
                    .animate(delay: 200.ms).fadeIn(),
                const SizedBox(height: 16),

                // ── Action grid ──────────────────────────────────────────────
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.2,
                  children: [
                    _ActionTile(
                      icon: Icons.receipt_long_rounded,
                      label: 'Orders',
                      subtitle: 'Manage queue',
                      color: VendoraColors.coffeePrimary,
                      delay: 250,
                      onTap: () => context.go('/vendor/orders'),
                    ),
                    _ActionTile(
                      icon: Icons.menu_book_rounded,
                      label: 'Menu',
                      subtitle: 'Manage items',
                      color: VendoraColors.brownMocha,
                      delay: 300,
                      onTap: () => context.go('/vendor/menu'),
                    ),
                    _ActionTile(
                      icon: Icons.bar_chart_rounded,
                      label: 'Analytics',
                      subtitle: 'Revenue & data',
                      color: VendoraColors.brownTaupe,
                      delay: 350,
                      onTap: () => context.go('/vendor/analytics'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label, value;
  final Color color;
  const _StatChip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(children: [
        Text(value, style: TextStyle(
            color: color, fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 2),
        Text(label,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center),
      ]),
    ),
  );
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label, subtitle;
  final Color color;
  final VoidCallback onTap;
  final int delay;
  const _ActionTile({
    required this.icon, required this.label, required this.subtitle,
    required this.color, required this.onTap, required this.delay,
  });

  @override
  Widget build(BuildContext context) => VendoraCard(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 26),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        ]),
      ],
    ),
  ).animate(delay: Duration(milliseconds: delay)).fadeIn().slideY(begin: 0.15);
}