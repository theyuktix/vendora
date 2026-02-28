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
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';

class CustomerMenuScreen extends ConsumerStatefulWidget {
  final String vendorUid;
  final String canteenName;
  const CustomerMenuScreen(
      {super.key, required this.vendorUid, required this.canteenName});

  @override
  ConsumerState<CustomerMenuScreen> createState() => _CustomerMenuScreenState();
}

class _CustomerMenuScreenState extends ConsumerState<CustomerMenuScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    // Init favorites listener
    final uid = ref.read(authServiceProvider).currentUser?.uid ?? '';
    if (uid.isNotEmpty) {
      ref.read(favoritesProvider.notifier).init(uid);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fs        = ref.read(firestoreServiceProvider);
    final cart      = ref.watch(cartProvider);
    final cartCount = cart.values.fold(0, (s, i) => s + i.quantity);
    final cartTotal = cart.values.fold(0.0, (s, i) => s + i.price * i.quantity);

    return Scaffold(
      backgroundColor: VendoraColors.creamBg,
      appBar: AppBar(
        backgroundColor: VendoraColors.brownDark,
        foregroundColor: VendoraColors.beige,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.canteenName,
              style: GoogleFonts.playfairDisplay(
                  color: VendoraColors.beige,
                  fontWeight: FontWeight.bold,
                  fontSize: 18)),
          Text('Tap items to add to cart',
              style: GoogleFonts.lato(
                  color: VendoraColors.brownTaupe, fontSize: 11)),
        ]),
        actions: [
          Stack(children: [
            IconButton(
              icon: const Icon(Icons.shopping_cart_rounded),
              onPressed:
              cart.isEmpty ? null : () => context.push('/customer/cart'),
            ),
            if (cart.isNotEmpty)
              Positioned(
                right: 8, top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                      color: VendoraColors.error, shape: BoxShape.circle),
                  child: Text(
                    '$cartCount',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ]),
        ],
      ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
        child: GestureDetector(
          onTap: () => context.push('/customer/cart'),
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            padding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: VendoraColors.coffeePrimary,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: VendoraColors.brownDark.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('$cartCount',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13)),
              ),
              const SizedBox(width: 12),
              const Text('View Cart',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15)),
              const Spacer(),
              Text('₹${cartTotal.toStringAsFixed(0)}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15)),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward_ios_rounded,
                  color: Colors.white, size: 14),
            ]),
          ),
        ),
      ),
      body: StreamBuilder<List<VendorMenuItem>>(
        stream: fs.watchVendorMenu(widget.vendorUid),
        builder: (_, snap) {
          if (!snap.hasData)
            return const VendoraLoader(message: 'Loading menu...');
          final allItems = snap.data!.where((i) => i.isAvailable).toList();
          if (allItems.isEmpty)
            return const VendoraEmpty(
              icon: Icons.menu_book_rounded,
              title: 'No Items Available',
              subtitle: 'This vendor has no available items right now.',
            );

          final categories = [
            'All',
            ...{...allItems.map((i) => i.category ?? 'Other')}
          ];

          final filtered = allItems.where((item) {
            final matchesSearch = _searchQuery.isEmpty ||
                (item.name ?? '')
                    .toLowerCase()
                    .contains(_searchQuery.toLowerCase());
            final matchesCategory = _selectedCategory == null ||
                (item.category ?? 'Other') == _selectedCategory;
            return matchesSearch && matchesCategory;
          }).toList();

          final grouped = <String, List<VendorMenuItem>>{};
          for (final item in filtered) {
            grouped.putIfAbsent(item.category ?? 'Other', () => []).add(item);
          }

          return Column(
            children: [
              // ── Search bar ────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search menu...',
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: VendoraColors.brownTaupe),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear_rounded,
                          color: VendoraColors.brownTaupe),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                        : null,
                    filled: true,
                    fillColor: VendoraColors.beige,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ).animate().fadeIn(),
              ),

              // ── Category chips ────────────────────────────────────────
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final cat = categories[i];
                    final isSelected = cat == 'All'
                        ? _selectedCategory == null
                        : _selectedCategory == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      onSelected: (_) => setState(() =>
                      _selectedCategory = cat == 'All' ? null : cat),
                      selectedColor: VendoraColors.coffeePrimary,
                      backgroundColor: VendoraColors.beige,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? VendoraColors.beige
                            : VendoraColors.brownDark,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        fontSize: 13,
                      ),
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    );
                  },
                ),
              ).animate(delay: 50.ms).fadeIn(),

              const SizedBox(height: 4),

              // ── Menu items ────────────────────────────────────────────
              Expanded(
                child: filtered.isEmpty
                    ? const VendoraEmpty(
                  icon: Icons.search_off_rounded,
                  title: 'No items found',
                  subtitle: 'Try a different search or category.',
                )
                    : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: grouped.entries
                      .map((entry) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 10),
                        child: Text(entry.key,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                color: VendoraColors
                                    .coffeePrimary)),
                      ),
                      ...entry.value.asMap().entries.map(
                            (e) => Padding(
                          padding: const EdgeInsets.only(
                              bottom: 10),
                          child: _MenuItemCard(
                            item: e.value,
                            vendorUid: widget.vendorUid,
                            canteenName: widget.canteenName,
                          )
                              .animate(
                              delay: Duration(
                                  milliseconds:
                                  e.key * 60))
                              .fadeIn(),
                        ),
                      ),
                    ],
                  ))
                      .toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MenuItemCard extends ConsumerWidget {
  final VendorMenuItem item;
  final String vendorUid;
  final String canteenName;
  const _MenuItemCard(
      {required this.item,
        required this.vendorUid,
        required this.canteenName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart       = ref.watch(cartProvider);
    final cartNotif  = ref.read(cartProvider.notifier);
    final favorites  = ref.watch(favoritesProvider);
    final favNotif   = ref.read(favoritesProvider.notifier);
    final uid        = ref.read(authServiceProvider).currentUser?.uid ?? '';
    final inCart     = cart[item.itemId];
    final isFav      = favorites.contains(item.itemId);

    return VendoraCard(
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        // Image
        Container(
          width: 60, height: 60,
          decoration: BoxDecoration(
            color: VendoraColors.brownTaupe.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: item.imageUrl != null
              ? ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(item.imageUrl!, fit: BoxFit.cover))
              : const Icon(Icons.fastfood_rounded,
              color: VendoraColors.brownTaupe, size: 28),
        ),
        const SizedBox(width: 12),

        // Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(
                  child: Text(item.name ?? '',
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                // Favorite heart button
                GestureDetector(
                  onTap: () => favNotif.toggle(uid, item.itemId),
                  child: Icon(
                    isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: isFav ? VendoraColors.error : VendoraColors.brownTaupe,
                    size: 20,
                  ),
                ),
              ]),
              const SizedBox(height: 4),
              Text(
                '₹${item.effectivePrice.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: VendoraColors.coffeePrimary,
                    fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),

        // Add / quantity control
        if (inCart == null)
          GestureDetector(
            onTap: () => cartNotif.addItem(
              vendorUid: vendorUid,
              canteenName: canteenName,
              item: item,
              context: context,
            ),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: VendoraColors.coffeePrimary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 20),
            ),
          )
        else
          Row(mainAxisSize: MainAxisSize.min, children: [
            _QtyButton(
              icon: Icons.remove,
              onTap: () => cartNotif.decrementItem(item.itemId),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text('${inCart.quantity}',
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            _QtyButton(
              icon: Icons.add,
              onTap: () => cartNotif.addItem(
                vendorUid: vendorUid,
                canteenName: canteenName,
                item: item,
                context: context,
              ),
            ),
          ]),
      ]),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: VendoraColors.coffeePrimary.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 18, color: VendoraColors.coffeePrimary),
    ),
  );
}