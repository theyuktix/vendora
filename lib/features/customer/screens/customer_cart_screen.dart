import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../providers/cart_provider.dart';

class CustomerCartScreen extends ConsumerWidget {
  const CustomerCartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart      = ref.watch(cartProvider);
    final cartNotif = ref.read(cartProvider.notifier);

    if (cart.isEmpty) {
      return Scaffold(
        appBar: const VendoraAppBar(title: 'Your Cart'),
        body: VendoraEmpty(
          icon: Icons.shopping_cart_outlined,
          title: 'Your cart is empty',
          subtitle: 'Add items from the menu to get started.',
          action: VendoraButton(
            label: 'Browse Food',
            onPressed: () => context.go('/customer'),
          ),
        ),
      );
    }

    final items = cart.values.toList();
    final total = cartNotif.total;

    return Scaffold(
      backgroundColor: VendoraColors.creamBg,
      appBar: VendoraAppBar(
        title: 'Your Cart',
        actions: [
          TextButton(
            onPressed: () {
              cartNotif.clearCart();
              context.pop(); // go back to menu
            },
            child: const Text('Clear', style: TextStyle(color: VendoraColors.error)),
          ),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final item = items[i];
              return VendoraCard(
                child: Row(children: [
                  Container(
                    width: 50, height: 50,
                    decoration: BoxDecoration(
                      color: VendoraColors.brownTaupe.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.fastfood_rounded,
                        color: VendoraColors.brownTaupe),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name,
                          style: Theme.of(context).textTheme.titleMedium),
                      Text('₹${item.price.toStringAsFixed(0)} each',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  )),
                  Row(children: [
                    _QtyBtn(icon: Icons.remove,
                        onTap: () => cartNotif.decrementItem(item.itemId)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text('${item.quantity}',
                          style: Theme.of(context).textTheme.titleMedium),
                    ),
                    _QtyBtn(
                      icon: Icons.add,
                      onTap: () {
                        final updated = Map<String, CartItem>.from(cart);
                        updated[item.itemId] = CartItem(
                          itemId: item.itemId, name: item.name,
                          price: item.price, quantity: item.quantity + 1,
                          imageUrl: item.imageUrl,
                        );
                        ref.read(cartProvider.notifier).state = updated;
                      },
                    ),
                  ]),
                  const SizedBox(width: 8),
                  Text('₹${(item.price * item.quantity).toStringAsFixed(0)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: VendoraColors.coffeePrimary,
                          fontWeight: FontWeight.bold)),
                ]),
              ).animate(delay: Duration(milliseconds: i * 60)).fadeIn();
            },
          ),
        ),

        // Order summary + place order
        Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          decoration: BoxDecoration(
            color: VendoraColors.beige,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [BoxShadow(
              color: VendoraColors.brownMocha.withOpacity(0.15),
              blurRadius: 12, offset: const Offset(0, -4),
            )],
          ),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Total', style: Theme.of(context).textTheme.titleLarge),
              Text('₹${total.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: VendoraColors.coffeePrimary,
                      fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity, height: 52,
              child: _PlaceOrderButton(total: total),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: VendoraColors.coffeePrimary.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 16, color: VendoraColors.coffeePrimary),
    ),
  );
}

class _PlaceOrderButton extends ConsumerStatefulWidget {
  final double total;
  const _PlaceOrderButton({required this.total});

  @override
  ConsumerState<_PlaceOrderButton> createState() => _PlaceOrderButtonState();
}

class _PlaceOrderButtonState extends ConsumerState<_PlaceOrderButton> {
  bool _loading = false;

  Future<void> _placeOrder() async {
    setState(() => _loading = true);
    try {
      final fs        = ref.read(firestoreServiceProvider);
      final uid       = ref.read(authServiceProvider).currentUser?.uid ?? '';
      final cartNotif = ref.read(cartProvider.notifier);
      final cart      = ref.read(cartProvider);

      final vendor = await fs.getVendor(cartNotif.vendorUid ?? '');
      if (vendor == null) throw Exception('Vendor not found');

      final orderItems = cart.values.map((i) => OrderItem(
        itemId:   i.itemId,
        name:     i.name,
        price:    i.price,
        quantity: i.quantity,
      )).toList();

      await fs.createOrder({
        'userId':      uid,
        'vendorUid':   cartNotif.vendorUid,
        'collegeId':   vendor.collegeId,
        'canteenId':   vendor.canteenId,
        'items':       orderItems.map((i) => i.toMap()).toList(),
        'status':      'PENDING',
        'totalAmount': widget.total,
      });

      cartNotif.clearCart();
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order placed successfully!')),
      );
      context.go('/customer/orders');
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to place order: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => VendoraButton(
    label: 'Place Order',
    icon: Icons.check_circle_rounded,
    isLoading: _loading,
    onPressed: _loading ? null : _placeOrder,
  );
}