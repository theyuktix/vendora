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

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fs = ref.read(firestoreServiceProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: VendoraColors.brownDark,
        title: Text('Admin Console', style: GoogleFonts.playfairDisplay(
            color: VendoraColors.beige, fontWeight: FontWeight.bold, fontSize: 20)),
        actions: [IconButton(
          icon: const Icon(Icons.logout_rounded, color: VendoraColors.beige),
          onPressed: () async { await ref.read(authServiceProvider).signOut(); context.go('/login'); },
        )],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Banner
          Container(
            width: double.infinity, padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [VendoraColors.brownDark, VendoraColors.mocaBrown],
                    begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(20)),
            child: Row(children: [
              const Icon(Icons.admin_panel_settings_rounded, color: VendoraColors.beige, size: 40),
              const SizedBox(width: 16),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Super Admin', style: GoogleFonts.playfairDisplay(
                    color: VendoraColors.beige, fontWeight: FontWeight.bold, fontSize: 18)),
                Text('Platform Management',
                    style: GoogleFonts.lato(color: VendoraColors.brownTaupe, fontSize: 13)),
              ]),
            ]),
          ).animate().fadeIn().slideY(begin: -0.1),

          const SizedBox(height: 24),
          Text('Management', style: Theme.of(context).textTheme.titleLarge).animate(delay: 100.ms).fadeIn(),
          const SizedBox(height: 16),

          GridView.count(
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.2,
            children: [
              _Tile(icon: Icons.school_rounded,        label: 'Colleges',    subtitle: 'Manage institutions', color: VendoraColors.coffeePrimary, delay: 150, onTap: () => context.go('/admin/colleges')),
              _Tile(icon: Icons.restaurant_rounded,    label: 'Canteens',    subtitle: 'Manage canteens',     color: VendoraColors.brownMocha,    delay: 200, onTap: () => _pickCollege(context, fs)),
              _Tile(icon: Icons.store_rounded,         label: 'Vendors',     subtitle: 'Manage vendors',      color: VendoraColors.brownTaupe,    delay: 250, onTap: () => context.go('/admin/vendors')),
              _Tile(icon: Icons.menu_book_rounded,     label: 'Super Menu',  subtitle: 'Global catalog',      color: VendoraColors.mocaBrown,     delay: 300, onTap: () => context.go('/admin/super-menu')),
            ],
          ),

          const SizedBox(height: 24),
          Text('Overview', style: Theme.of(context).textTheme.titleLarge).animate(delay: 350.ms).fadeIn(),
          const SizedBox(height: 12),

          StreamBuilder<List<VendorModel>>(
            stream: fs.watchVendors(),
            builder: (_, snap) {
              final vendors = snap.data ?? [];
              final active  = vendors.where((v) => v.isActive).length;
              return Row(children: [
                Expanded(child: _Stat(label: 'Total Vendors', value: '${vendors.length}', icon: Icons.store_rounded, color: VendoraColors.coffeePrimary)),
                const SizedBox(width: 12),
                Expanded(child: _Stat(label: 'Active', value: '$active', icon: Icons.check_circle_rounded, color: VendoraColors.success)),
              ]).animate(delay: 400.ms).fadeIn();
            },
          ),
        ]),
      ),
    );
  }

  void _pickCollege(BuildContext context, FirestoreService fs) {
    showModalBottomSheet(
      context: context, backgroundColor: VendoraColors.creamBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Select College', style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 16),
          StreamBuilder<List<CollegeModel>>(
            stream: fs.watchColleges(),
            builder: (_, snap) {
              if (!snap.hasData) return const VendoraLoader();
              return ListView.builder(
                shrinkWrap: true, itemCount: snap.data!.length,
                itemBuilder: (_, i) {
                  final c = snap.data![i];
                  return ListTile(
                    leading: const Icon(Icons.school_rounded, color: VendoraColors.coffeePrimary),
                    title: Text(c.name), subtitle: Text(c.city),
                    onTap: () { Navigator.pop(ctx); context.go('/admin/canteens/${c.id}'); },
                  );
                },
              );
            },
          ),
        ]),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon; final String label, subtitle; final Color color;
  final VoidCallback onTap; final int delay;
  const _Tile({required this.icon, required this.label, required this.subtitle,
    required this.color, required this.onTap, required this.delay});

  @override
  Widget build(BuildContext context) => VendoraCard(
    onTap: onTap,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Container(padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 26)),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      ]),
    ]),
  ).animate(delay: Duration(milliseconds: delay)).fadeIn().slideY(begin: 0.15);
}

class _Stat extends StatelessWidget {
  final String label, value; final IconData icon; final Color color;
  const _Stat({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: VendoraColors.beige, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VendoraColors.brownTaupe.withOpacity(0.3))),
    child: Row(children: [
      Icon(icon, color: color, size: 28), const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ]),
    ]),
  );
}