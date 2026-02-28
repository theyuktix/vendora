import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../../../core/services/auth_service.dart';

class CanteensScreen extends ConsumerWidget {
  final String collegeId;
  const CanteensScreen({super.key, required this.collegeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fs = ref.read(firestoreServiceProvider);
    return Scaffold(
      appBar: const VendoraAppBar(title: 'Canteens'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: VendoraColors.coffeePrimary, foregroundColor: VendoraColors.beige,
        icon: const Icon(Icons.add), label: const Text('Add Canteen'),
        onPressed: () => _addDialog(context, fs),
      ),
      body: StreamBuilder<List<CanteenModel>>(
        stream: fs.watchCanteens(collegeId),
        builder: (_, snap) {
          if (!snap.hasData) return const VendoraLoader();
          final list = snap.data!;
          if (list.isEmpty) return const VendoraEmpty(icon: Icons.restaurant_rounded, title: 'No Canteens', subtitle: 'Tap + to add one.');
          return ListView.separated(
            padding: const EdgeInsets.all(16), itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => VendoraCard(child: Row(children: [
              Container(padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: VendoraColors.brownMocha.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.restaurant_rounded, color: VendoraColors.brownMocha)),
              const SizedBox(width: 14),
              Expanded(child: Text(list[i].name, style: Theme.of(context).textTheme.titleMedium)),
              Switch(value: list[i].isActive, activeColor: VendoraColors.coffeePrimary,
                  onChanged: (v) => fs.updateCanteen(list[i].id, {'isActive': v})),
            ])),
          );
        },
      ),
    );
  }

  void _addDialog(BuildContext context, FirestoreService fs) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: VendoraColors.creamBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Add Canteen', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 20),
          TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Canteen Name', prefixIcon: Icon(Icons.restaurant_rounded))),
          const SizedBox(height: 20),
          VendoraButton(label: 'Create', onPressed: () async {
            if (ctrl.text.isEmpty) return;
            await fs.createCanteen({'name': ctrl.text.trim(), 'collegeId': collegeId, 'isActive': true, 'createdAt': null});
            Navigator.pop(ctx);
          }),
        ]),
      ),
    );
  }
}