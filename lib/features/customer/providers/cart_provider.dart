import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/models.dart';

class CartItem {
  final String itemId;
  final String name;
  final double price;
  int quantity;
  final String? imageUrl;

  CartItem({
    required this.itemId, required this.name,
    required this.price,  required this.quantity,
    this.imageUrl,
  });
}

class CartNotifier extends StateNotifier<Map<String, CartItem>> {
  CartNotifier() : super({});

  String? _vendorUid;
  String? _canteenName;

  String? get vendorUid   => _vendorUid;
  String? get canteenName => _canteenName;

  void addItem({
    required String vendorUid,
    required String canteenName,
    required VendorMenuItem item,
    required BuildContext context,
  }) {
    // If adding from a different vendor, warn user
    if (_vendorUid != null && _vendorUid != vendorUid && state.isNotEmpty) {
      _showVendorConflictDialog(context, vendorUid, canteenName, item);
      return;
    }

    _vendorUid   = vendorUid;
    _canteenName = canteenName;

    final existing = state[item.itemId];
    state = {
      ...state,
      item.itemId: CartItem(
        itemId:   item.itemId,
        name:     item.name ?? '',
        price:    item.effectivePrice,
        quantity: (existing?.quantity ?? 0) + 1,
        imageUrl: item.imageUrl,
      ),
    };
  }

  void decrementItem(String itemId) {
    final existing = state[itemId];
    if (existing == null) return;
    if (existing.quantity <= 1) {
      removeItem(itemId);
    } else {
      state = {
        ...state,
        itemId: CartItem(
          itemId:   existing.itemId,
          name:     existing.name,
          price:    existing.price,
          quantity: existing.quantity - 1,
          imageUrl: existing.imageUrl,
        ),
      };
    }
  }

  void removeItem(String itemId) {
    final updated = Map<String, CartItem>.from(state);
    updated.remove(itemId);
    state = updated;
    if (updated.isEmpty) {
      _vendorUid   = null;
      _canteenName = null;
    }
  }

  void clearCart() {
    state       = {};
    _vendorUid  = null;
    _canteenName = null;
  }

  double get total => state.values.fold(0.0, (s, i) => s + i.price * i.quantity);
  int    get count => state.values.fold(0,   (s, i) => s + i.quantity);

  void _showVendorConflictDialog(
      BuildContext context, String newVendorUid,
      String newCanteenName, VendorMenuItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: VendoraColors.creamBg,
        title: const Text('Start a new cart?'),
        content: const Text(
            'Your cart has items from another vendor. Starting a new cart will clear your current items.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Keep current')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              clearCart();
              addItem(vendorUid: newVendorUid, canteenName: newCanteenName,
                  item: item, context: context);
            },
            child: const Text('Start new cart'),
          ),
        ],
      ),
    );
  }
}

// ignore: non_constant_identifier_names
final cartProvider = StateNotifierProvider<CartNotifier, Map<String, CartItem>>(
      (ref) => CartNotifier(),
);