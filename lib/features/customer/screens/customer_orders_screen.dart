import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../providers/cart_provider.dart';

class CustomerOrdersScreen extends ConsumerWidget {
  const CustomerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.read(authServiceProvider).currentUser?.uid ?? '';
    final fs  = ref.read(firestoreServiceProvider);

    return Scaffold(
      appBar: const VendoraAppBar(title: 'My Orders'),
      body: StreamBuilder<List<OrderModel>>(
        stream: fs.watchCustomerOrders(uid),
        builder: (_, snap) {
          if (!snap.hasData) return const VendoraLoader();
          final orders = snap.data!;
          if (orders.isEmpty) return const VendoraEmpty(
            icon: Icons.receipt_long_rounded,
            title: 'No Orders Yet',
            subtitle: 'Your order history will appear here.',
          );
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) => _OrderCard(order: orders[i])
                .animate(delay: Duration(milliseconds: i * 60)).fadeIn(),
          );
        },
      ),
    );
  }
}

class _OrderCard extends ConsumerWidget {
  final OrderModel order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartNotif = ref.read(cartProvider.notifier);

    return VendoraCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header row
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('#${order.id.substring(0, 6).toUpperCase()}',
              style: Theme.of(context).textTheme.titleMedium),
          StatusBadge.fromStatus(order.status.value),
        ]),
        if (order.createdAt != null)
          Text(
            DateFormat('dd MMM yyyy, hh:mm a').format(order.createdAt!),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        const Divider(height: 16),

        // Items
        Text(
          order.items.map((i) => '${i.quantity}x ${i.name}').join(', '),
          style: Theme.of(context).textTheme.bodyMedium,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),

        // Footer row
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('${order.items.length} item(s)',
              style: Theme.of(context).textTheme.bodySmall),
          Text(
            '₹${order.totalAmount.toStringAsFixed(0)}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: VendoraColors.coffeePrimary,
                fontWeight: FontWeight.bold),
          ),
        ]),

        const SizedBox(height: 12),

        // Reorder button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.replay_rounded, size: 16),
            label: const Text('Reorder'),
            style: OutlinedButton.styleFrom(
              foregroundColor: VendoraColors.coffeePrimary,
              side: const BorderSide(color: VendoraColors.coffeePrimary),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            onPressed: () => _reorder(context, ref, cartNotif),
          ),
        ),
      ]),
    );
  }

  void _reorder(BuildContext context, WidgetRef ref, CartNotifier cartNotif) {
    // If cart has items from a different vendor, warn first
    final currentVendor = cartNotif.vendorUid;
    if (currentVendor != null &&
        currentVendor != order.vendorUid &&
        ref.read(cartProvider).isNotEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: VendoraColors.creamBg,
          title: const Text('Start a new cart?'),
          content: const Text(
              'Your cart has items from another vendor. Reordering will clear your current cart.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _addReorderToCart(context, cartNotif);
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: VendoraColors.coffeePrimary),
              child: const Text('Reorder',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
      return;
    }
    _addReorderToCart(context, cartNotif);
  }

  void _addReorderToCart(BuildContext context, CartNotifier cartNotif) {
    cartNotif.clearCart();

    // Add all items from the old order back to cart
    for (final item in order.items) {
      final menuItem = VendorMenuItem(
        itemId:      item.itemId,
        isAvailable: true,
        name:        item.name,
        basePrice:   item.price,
      );
      for (int q = 0; q < item.quantity; q++) {
        cartNotif.addItem(
          vendorUid:   order.vendorUid,
          canteenName: '',
          item:        menuItem,
          context:     context,
        );
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Items added to cart!')),
    );
    context.push('/customer/cart');
  }
}