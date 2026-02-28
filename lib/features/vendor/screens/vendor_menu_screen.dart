import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/shared_widgets.dart';

class VendorMenuScreen extends ConsumerStatefulWidget {
  const VendorMenuScreen({super.key});
  @override
  ConsumerState<VendorMenuScreen> createState() => _State();
}

class _State extends ConsumerState<VendorMenuScreen> with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);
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
        title: const Text('My Menu'),
        bottom: TabBar(
          controller: _tab, labelColor: VendoraColors.beige,
          unselectedLabelColor: VendoraColors.brownTaupe, indicatorColor: VendoraColors.brownTaupe,
          tabs: const [Tab(text: 'My Items'), Tab(text: 'Add from Catalog')],
        ),
      ),
      body: TabBarView(controller: _tab, children: [
        _MyItems(vendorUid: uid, fs: fs),
        _Catalog(vendorUid: uid, fs: fs),
      ]),
    );
  }
}

class _MyItems extends StatelessWidget {
  final String vendorUid; final FirestoreService fs;
  const _MyItems({required this.vendorUid, required this.fs});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<VendorMenuItem>>(
      stream: fs.watchVendorMenu(vendorUid),
      builder: (_, snap) {
        if (!snap.hasData) return const VendoraLoader();
        final items = snap.data!;
        if (items.isEmpty) return const VendoraEmpty(icon: Icons.menu_book_rounded, title: 'No items yet', subtitle: 'Go to "Add from Catalog" tab.');

        final grouped = <String, List<VendorMenuItem>>{};
        for (final i in items) grouped.putIfAbsent(i.category ?? 'Other', () => []).add(i);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: grouped.entries.map((e) => Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(e.key, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: VendoraColors.coffeePrimary))),
            ...e.value.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: VendoraCard(child: Row(children: [
                Container(width: 48, height: 48,
                    decoration: BoxDecoration(color: VendoraColors.brownTaupe.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.fastfood_rounded, color: VendoraColors.brownTaupe)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item.name ?? '', style: Theme.of(context).textTheme.titleMedium),
                  Text('₹${item.effectivePrice.toStringAsFixed(0)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: VendoraColors.coffeePrimary, fontWeight: FontWeight.w600)),
                ])),
                Switch(value: item.isAvailable, activeColor: VendoraColors.coffeePrimary,
                    onChanged: (v) => fs.toggleVendorMenuItemAvailability(vendorUid, item.itemId, v)),
                IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20, color: VendoraColors.brownMocha),
                    onPressed: () => _editPrice(context, item, vendorUid, fs)),
                IconButton(
                    icon: const Icon(Icons.remove_circle_outline_rounded, color: VendoraColors.error),
                    onPressed: () => fs.removeItemFromVendorMenu(vendorUid, item.itemId)),
              ])),
            )),
          ],
          )).toList(),
        );
      },
    );
  }

  void _editPrice(BuildContext context, VendorMenuItem item, String uid, FirestoreService fs) {
    final ctrl = TextEditingController(text: item.priceOverride?.toStringAsFixed(0) ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: VendoraColors.creamBg,
        title: Text('Edit Price — ${item.name}'),
        content: TextField(controller: ctrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
                labelText: 'Custom Price (₹)',
                hintText: 'Base: ₹${item.basePrice?.toStringAsFixed(0) ?? "—"}',
                prefixIcon: const Icon(Icons.currency_rupee_rounded))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(onPressed: () {
            fs.updateVendorMenuItemPrice(uid, item.itemId, double.tryParse(ctrl.text));
            Navigator.pop(ctx);
          }, child: const Text('Save')),
        ],
      ),
    );
  }
}

class _Catalog extends StatelessWidget {
  final String vendorUid; final FirestoreService fs;
  const _Catalog({required this.vendorUid, required this.fs});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<SuperMenuItem>>(
      stream: fs.watchSuperMenu(),
      builder: (_, superSnap) {
        if (!superSnap.hasData) return const VendoraLoader();
        return StreamBuilder<List<VendorMenuItem>>(
          stream: fs.watchVendorMenu(vendorUid),
          builder: (_, mySnap) {
            final myIds = mySnap.data?.map((i) => i.itemId).toSet() ?? {};
            final items = superSnap.data!;
            return ListView.separated(
              padding: const EdgeInsets.all(16), itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final item   = items[i];
                final isAdded = myIds.contains(item.id);
                return VendoraCard(child: Row(children: [
                  Container(width: 48, height: 48,
                      decoration: BoxDecoration(color: VendoraColors.brownTaupe.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.fastfood_rounded, color: VendoraColors.brownTaupe)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.name, style: Theme.of(context).textTheme.titleMedium),
                    Text('${item.category} · ₹${item.basePrice.toStringAsFixed(0)}', style: Theme.of(context).textTheme.bodySmall),
                  ])),
                  isAdded
                      ? const Chip(
                      label: Text('Added', style: TextStyle(color: VendoraColors.success, fontWeight: FontWeight.w600)),
                      backgroundColor: Color(0x264CAF50),
                      side: BorderSide(color: VendoraColors.success))
                      : IconButton(
                      icon: const Icon(Icons.add_circle_rounded, color: VendoraColors.coffeePrimary, size: 30),
                      onPressed: () => fs.addItemToVendorMenu(vendorUid, item.id, null)),
                ]));
              },
            );
          },
        );
      },
    );
  }
}