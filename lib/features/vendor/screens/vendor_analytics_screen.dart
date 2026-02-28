import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/shared_widgets.dart';

class VendorAnalyticsScreen extends ConsumerWidget {
  const VendorAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.read(authServiceProvider).currentUser?.uid ?? '';
    final fs  = ref.read(firestoreServiceProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: VendoraColors.brownDark,
        foregroundColor: VendoraColors.beige,
        automaticallyImplyLeading: false,
        title: const Text('Analytics'),
      ),
      body: StreamBuilder<List<OrderModel>>(
        stream: fs.watchVendorOrders(uid),
        builder: (_, snap) {
          if (!snap.hasData) return const VendoraLoader();
          final orders    = snap.data!;
          final completed = orders.where((o) => o.status == OrderStatus.completed).toList();
          final today     = DateTime.now();
          final todayList = completed.where((o) => o.createdAt != null &&
              o.createdAt!.day == today.day && o.createdAt!.month == today.month).toList();
          final revenue      = completed.fold(0.0, (s, o) => s + o.totalAmount);
          final todayRevenue = todayList.fold(0.0, (s, o) => s + o.totalAmount);

          final itemCounts = <String, int>{};
          for (final o in completed) for (final i in o.items) itemCounts[i.name] = (itemCounts[i.name] ?? 0) + i.quantity;
          final topItems = (itemCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(5).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: _Card(label: 'Total Revenue', value: '₹${revenue.toStringAsFixed(0)}', icon: Icons.currency_rupee_rounded, color: VendoraColors.coffeePrimary)),
                const SizedBox(width: 12),
                Expanded(child: _Card(label: "Today's Revenue", value: '₹${todayRevenue.toStringAsFixed(0)}', icon: Icons.today_rounded, color: VendoraColors.success)),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _Card(label: 'Total Orders', value: '${completed.length}', icon: Icons.receipt_long_rounded, color: VendoraColors.brownMocha)),
                const SizedBox(width: 12),
                Expanded(child: _Card(label: "Today's Orders", value: '${todayList.length}', icon: Icons.shopping_bag_rounded, color: VendoraColors.info)),
              ]),

              if (topItems.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text('Top Selling Items', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                ...topItems.asMap().entries.map((e) {
                  final rank = e.key + 1;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(color: VendoraColors.beige, borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: VendoraColors.brownTaupe.withOpacity(0.3))),
                    child: Row(children: [
                      Container(width: 32, height: 32,
                          decoration: BoxDecoration(
                              color: rank == 1 ? VendoraColors.warning.withOpacity(0.2) : VendoraColors.brownTaupe.withOpacity(0.1),
                              shape: BoxShape.circle),
                          child: Center(child: Text('$rank', style: TextStyle(fontWeight: FontWeight.bold,
                              color: rank == 1 ? VendoraColors.warning : VendoraColors.brownMocha)))),
                      const SizedBox(width: 12),
                      Expanded(child: Text(e.value.key, style: Theme.of(context).textTheme.bodyLarge)),
                      Text('${e.value.value} sold', style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: VendoraColors.coffeePrimary, fontWeight: FontWeight.w600)),
                    ]),
                  );
                }),
              ],

              if (completed.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text('Recent Orders', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                ...completed.take(5).map((o) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: VendoraColors.beige, borderRadius: BorderRadius.circular(12)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('#${o.id.substring(0, 6).toUpperCase()}', style: Theme.of(context).textTheme.titleMedium),
                      if (o.createdAt != null) Text(DateFormat('dd MMM, hh:mm a').format(o.createdAt!), style: Theme.of(context).textTheme.bodySmall),
                    ]),
                    Text('₹${o.totalAmount.toStringAsFixed(0)}', style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: VendoraColors.coffeePrimary, fontWeight: FontWeight.bold)),
                  ]),
                )),
              ],
            ]),
          );
        },
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String label, value; final IconData icon; final Color color;
  const _Card({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.25))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: color),
      const SizedBox(height: 8),
      Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ]),
  );
}