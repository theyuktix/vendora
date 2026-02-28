import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/shared_widgets.dart';

class VendorsScreen extends ConsumerWidget {
  const VendorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fs = ref.read(firestoreServiceProvider);
    return Scaffold(
      appBar: const VendoraAppBar(title: 'Vendors'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: VendoraColors.coffeePrimary, foregroundColor: VendoraColors.beige,
        icon: const Icon(Icons.person_add_rounded), label: const Text('Add Vendor'),
        onPressed: () => _addDialog(context, ref, fs),
      ),
      body: StreamBuilder<List<VendorModel>>(
        stream: fs.watchVendors(),
        builder: (_, snap) {
          if (!snap.hasData) return const VendoraLoader();
          final list = snap.data!;
          if (list.isEmpty) return const VendoraEmpty(icon: Icons.store_rounded, title: 'No Vendors', subtitle: 'Create vendor accounts and assign them to canteens.');
          return ListView.separated(
            padding: const EdgeInsets.all(16), itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => VendoraCard(child: Row(children: [
              CircleAvatar(
                  backgroundColor: VendoraColors.brownMocha.withOpacity(0.15), radius: 24,
                  child: Text(list[i].name.isNotEmpty ? list[i].name[0].toUpperCase() : 'V',
                      style: const TextStyle(color: VendoraColors.brownMocha, fontWeight: FontWeight.bold, fontSize: 18))),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(list[i].name, style: Theme.of(context).textTheme.titleMedium),
                Text(list[i].email, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 4),
                StatusBadge(
                    label: list[i].isActive ? 'Active' : 'Suspended',
                    color: list[i].isActive ? VendoraColors.success : VendoraColors.error),
              ])),
              Switch(value: list[i].isActive, activeColor: VendoraColors.coffeePrimary,
                  onChanged: (v) => fs.updateVendorStatus(list[i].uid, v)),
            ])),
          );
        },
      ),
    );
  }

  void _addDialog(BuildContext context, WidgetRef ref, FirestoreService fs) {
    final nameCtrl  = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl  = TextEditingController();
    String? selCollegeId, selCanteenId;

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: VendoraColors.creamBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => SingleChildScrollView(
          padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Create Vendor Account', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            TextField(controller: nameCtrl,  decoration: const InputDecoration(labelText: 'Vendor Name',  prefixIcon: Icon(Icons.person_rounded))),
            const SizedBox(height: 12),
            TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_rounded))),
            const SizedBox(height: 12),
            TextField(controller: passCtrl,  obscureText: true,
                decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock_rounded))),
            const SizedBox(height: 12),

            StreamBuilder<List<CollegeModel>>(
              stream: fs.watchColleges(activeOnly: true),
              builder: (_, snap) => DropdownButtonFormField<String>(
                value: selCollegeId, hint: const Text('Select College'),
                decoration: const InputDecoration(prefixIcon: Icon(Icons.school_rounded)),
                items: (snap.data ?? []).map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                onChanged: (v) => setState(() { selCollegeId = v; selCanteenId = null; }),
              ),
            ),
            const SizedBox(height: 12),

            if (selCollegeId != null)
              StreamBuilder<List<CanteenModel>>(
                stream: fs.watchCanteens(selCollegeId!, activeOnly: true),
                builder: (_, snap) => DropdownButtonFormField<String>(
                  value: selCanteenId, hint: const Text('Select Canteen'),
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.restaurant_rounded)),
                  items: (snap.data ?? []).map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                  onChanged: (v) => setState(() => selCanteenId = v),
                ),
              ),

            const SizedBox(height: 20),
            VendoraButton(label: 'Create Vendor', onPressed: () async {
              if ([nameCtrl.text, emailCtrl.text, passCtrl.text].any((s) => s.isEmpty)
                  || selCollegeId == null || selCanteenId == null) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fill all fields.')));
                return;
              }
              try {
                // AFTER
                final uid = await ref.read(authServiceProvider)
                    .createVendorAccount(emailCtrl.text.trim(), passCtrl.text);
                await fs.createUser(uid, 'VENDOR');
                await fs.createVendor(uid, {
                  'name': nameCtrl.text.trim(), 'email': emailCtrl.text.trim(),
                  'collegeId': selCollegeId, 'canteenId': selCanteenId,
                  'isActive': true,
                });
                if (!context.mounted) return;
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vendor created!')));
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            }),
          ]),
        ),
      ),
    );
  }
}