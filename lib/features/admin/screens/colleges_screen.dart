import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../../../core/services/auth_service.dart';

class CollegesScreen extends ConsumerWidget {
  const CollegesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fs = ref.read(firestoreServiceProvider);
    return Scaffold(
      appBar: const VendoraAppBar(title: 'Colleges'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: VendoraColors.coffeePrimary, foregroundColor: VendoraColors.beige,
        icon: const Icon(Icons.add), label: const Text('Add College'),
        onPressed: () => _addDialog(context, fs),
      ),
      body: StreamBuilder<List<CollegeModel>>(
        stream: fs.watchColleges(),
        builder: (_, snap) {
          if (!snap.hasData) return const VendoraLoader(message: 'Loading...');
          final list = snap.data!;
          if (list.isEmpty) return const VendoraEmpty(icon: Icons.school_rounded, title: 'No Colleges Yet', subtitle: 'Tap + to add one.');
          return ListView.separated(
            padding: const EdgeInsets.all(16), itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => VendoraCard(child: Row(children: [
              Container(padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: VendoraColors.coffeePrimary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.school_rounded, color: VendoraColors.coffeePrimary)),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(list[i].name, style: Theme.of(context).textTheme.titleMedium),
                Text(list[i].city, style: Theme.of(context).textTheme.bodyMedium),
              ])),
              Switch(value: list[i].isActive, activeColor: VendoraColors.coffeePrimary,
                  onChanged: (v) => fs.updateCollege(list[i].id, {'isActive': v})),
            ])),
          );
        },
      ),
    );
  }

  void _addDialog(BuildContext context, FirestoreService fs) {
    final nameCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: VendoraColors.creamBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Add College', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 20),
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'College Name', prefixIcon: Icon(Icons.school_rounded))),
          const SizedBox(height: 12),
          TextField(controller: cityCtrl, decoration: const InputDecoration(labelText: 'City', prefixIcon: Icon(Icons.location_city_rounded))),
          const SizedBox(height: 20),
          VendoraButton(label: 'Create', onPressed: () async {
            if (nameCtrl.text.isEmpty || cityCtrl.text.isEmpty) return;
            await fs.createCollege({'name': nameCtrl.text.trim(), 'city': cityCtrl.text.trim(), 'isActive': true, 'createdAt': null});
            Navigator.pop(ctx);
          }),
        ]),
      ),
    );
  }
}