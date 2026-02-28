import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../../../core/services/auth_service.dart';

class SuperMenuScreen extends ConsumerWidget {
  const SuperMenuScreen({super.key});

  static const _categories = ['Snacks', 'Beverages', 'Meals', 'Desserts', 'Breakfast'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fs = ref.read(firestoreServiceProvider);
    return Scaffold(
      appBar: const VendoraAppBar(title: 'Super Menu'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: VendoraColors.coffeePrimary, foregroundColor: VendoraColors.beige,
        icon: const Icon(Icons.add), label: const Text('Add Item'),
        onPressed: () => _addDialog(context, fs),
      ),
      body: StreamBuilder<List<SuperMenuItem>>(
        stream: fs.watchSuperMenu(),
        builder: (_, snap) {
          if (!snap.hasData) return const VendoraLoader();
          final items = snap.data!;
          if (items.isEmpty) return const VendoraEmpty(icon: Icons.menu_book_rounded, title: 'No Items', subtitle: 'Add items to the global catalog.');

          final grouped = <String, List<SuperMenuItem>>{};
          for (final item in items) grouped.putIfAbsent(item.category, () => []).add(item);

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
                      child: item.imageUrl != null
                          ? ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(item.imageUrl!, fit: BoxFit.cover))
                          : const Icon(Icons.fastfood_rounded, color: VendoraColors.brownTaupe)),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.name, style: Theme.of(context).textTheme.titleMedium),
                    Text(item.category, style: Theme.of(context).textTheme.bodySmall),
                  ])),
                  Text('₹${item.basePrice.toStringAsFixed(0)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: VendoraColors.coffeePrimary, fontWeight: FontWeight.bold)),
                ])),
              )),
            ],
            )).toList(),
          );
        },
      ),
    );
  }

  void _addDialog(BuildContext context, FirestoreService fs) {
    final nameCtrl  = TextEditingController();
    final priceCtrl = TextEditingController();
    String? selCategory;
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: VendoraColors.creamBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Add Menu Item', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Item Name', prefixIcon: Icon(Icons.fastfood_rounded))),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: selCategory, hint: const Text('Category'),
              decoration: const InputDecoration(prefixIcon: Icon(Icons.category_rounded)),
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => selCategory = v),
            ),
            const SizedBox(height: 12),
            TextField(controller: priceCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Base Price (₹)', prefixIcon: Icon(Icons.currency_rupee_rounded))),
            const SizedBox(height: 20),
            VendoraButton(label: 'Add to Catalog', onPressed: () async {
              if (nameCtrl.text.isEmpty || selCategory == null || priceCtrl.text.isEmpty) return;
              await fs.addSuperMenuItem({
                'name': nameCtrl.text.trim(), 'category': selCategory,
                'basePrice': double.tryParse(priceCtrl.text) ?? 0,
                'isActive': true, 'imageUrl': null, 'createdAt': null,
              });
              Navigator.pop(ctx);
            }),
          ]),
        ),
      ),
    );
  }
}