import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/shared_widgets.dart';

class VendorOrdersScreen extends ConsumerStatefulWidget {
  const VendorOrdersScreen({super.key});
  @override
  ConsumerState<VendorOrdersScreen> createState() => _State();
}

class _State extends ConsumerState<VendorOrdersScreen> with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 4, vsync: this);
  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final uid = ref.read(authServiceProvider).currentUser?.uid ?? '';
    final fs  = ref.read(firestoreServiceProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: VendoraColors.brownDark,
        foregroundColor: VendoraColors.beige,
        automaticallyImplyLeading: false,
        title: const Text('Order Queue'),
        bottom: TabBar(
          controller: _tab, isScrollable: true, tabAlignment: TabAlignment.start,
          labelColor: VendoraColors.beige, unselectedLabelColor: VendoraColors.brownTaupe,
          indicatorColor: VendoraColors.brownTaupe,
          tabs: const [Tab(text: 'Pending'), Tab(text: 'Accepted'), Tab(text: 'Completed'), Tab(text: 'Rejected')],
        ),
      ),
      body: StreamBuilder<List<OrderModel>>(
        stream: fs.watchVendorOrders(uid),
        builder: (_, snap) {
          if (!snap.hasData) return const VendoraLoader(message: 'Loading orders...');
          final all = snap.data!;
          return TabBarView(controller: _tab, children: [
            _List(orders: all.where((o) => o.status == OrderStatus.pending).toList(),   empty: 'No pending orders',   fs: fs),
            _List(orders: all.where((o) => o.status == OrderStatus.accepted).toList(),  empty: 'No accepted orders',  fs: fs),
            _List(orders: all.where((o) => o.status == OrderStatus.completed).toList(), empty: 'No completed orders', fs: fs),
            _List(orders: all.where((o) => o.status == OrderStatus.rejected).toList(),  empty: 'No rejected orders',  fs: fs),
          ]);
        },
      ),
    );
  }
}

class _List extends StatelessWidget {
  final List<OrderModel> orders; final String empty; final FirestoreService fs;
  const _List({required this.orders, required this.empty, required this.fs});

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) return VendoraEmpty(icon: Icons.receipt_long_rounded, title: empty);
    return ListView.separated(
      padding: const EdgeInsets.all(16), itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _Card(order: orders[i], fs: fs)
          .animate(delay: Duration(milliseconds: i * 60)).fadeIn().slideY(begin: 0.1),
    );
  }
}

class _Card extends StatelessWidget {
  final OrderModel order; final FirestoreService fs;
  const _Card({required this.order, required this.fs});

  @override
  Widget build(BuildContext context) {
    final time = order.createdAt != null ? DateFormat('hh:mm a').format(order.createdAt!) : '';
    return VendoraCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Order #${order.id.substring(0, 6).toUpperCase()}', style: Theme.of(context).textTheme.titleMedium),
        StatusBadge.fromStatus(order.status.value),
      ]),
      if (time.isNotEmpty) ...[const SizedBox(height: 4), Text(time, style: Theme.of(context).textTheme.bodySmall)],
      const Divider(height: 20),
      ...order.items.map((item) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('${item.quantity}x ${item.name}', style: Theme.of(context).textTheme.bodyLarge),
          Text('₹${item.subtotal.toStringAsFixed(0)}', style: Theme.of(context).textTheme.bodyMedium),
        ]),
      )),
      const Divider(height: 16),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Total', style: Theme.of(context).textTheme.titleMedium),
        Text('₹${order.totalAmount.toStringAsFixed(0)}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: VendoraColors.coffeePrimary, fontWeight: FontWeight.bold)),
      ]),
      if (order.status == OrderStatus.pending) ...[
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: OutlinedButton(
              style: OutlinedButton.styleFrom(foregroundColor: VendoraColors.error, side: const BorderSide(color: VendoraColors.error)),
              onPressed: () => fs.updateOrderStatus(order.id, OrderStatus.rejected),
              child: const Text('Reject'))),
          const SizedBox(width: 10),
          Expanded(child: VendoraButton(label: 'Accept',
              onPressed: () => fs.updateOrderStatus(order.id, OrderStatus.accepted))),
        ]),
      ] else if (order.status == OrderStatus.accepted) ...[
        const SizedBox(height: 12),
        SizedBox(width: double.infinity,
            child: VendoraButton(label: 'Mark Completed', icon: Icons.check_circle_rounded,
                onPressed: () => fs.updateOrderStatus(order.id, OrderStatus.completed))),
      ],
    ]));
  }
}