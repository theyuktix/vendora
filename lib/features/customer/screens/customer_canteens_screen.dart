import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/shared_widgets.dart';

class CustomerCanteensScreen extends ConsumerWidget {
  final String collegeId;
  final String collegeName;
  const CustomerCanteensScreen({
    super.key, required this.collegeId, required this.collegeName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fs = ref.read(firestoreServiceProvider);

    return Scaffold(
      appBar: VendoraAppBar(title: collegeName.isEmpty ? 'Canteens' : collegeName),
      body: StreamBuilder<List<CanteenModel>>(
        stream: fs.watchCanteens(collegeId, activeOnly: true),
        builder: (_, snap) {
          if (!snap.hasData) return const VendoraLoader(message: 'Loading canteens...');
          final canteens = snap.data!;
          if (canteens.isEmpty) return const VendoraEmpty(
            icon: Icons.restaurant_rounded,
            title: 'No Canteens Available',
            subtitle: 'No active canteens in this college right now.',
          );

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: canteens.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final canteen = canteens[i];
              return _CanteenCard(canteen: canteen, collegeId: collegeId)
                  .animate(delay: Duration(milliseconds: i * 80)).fadeIn().slideY(begin: 0.1);
            },
          );
        },
      ),
    );
  }
}

class _CanteenCard extends ConsumerWidget {
  final CanteenModel canteen;
  final String collegeId;
  const _CanteenCard({required this.canteen, required this.collegeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fs = ref.read(firestoreServiceProvider);

    return StreamBuilder<List<VendorModel>>(
      stream: fs.watchVendorsByCanteen(canteen.id),
      builder: (_, snap) {
        final vendors       = snap.data ?? [];
        final activeVendors = vendors.where((v) => v.isActive).length;

        return VendoraCard(
          onTap: activeVendors == 0 ? null : () {
            // If only one vendor, go straight to menu
            if (vendors.length == 1) {
              context.push(
                '/customer/menu/${vendors.first.uid}?canteen=${Uri.encodeComponent(canteen.name)}',
              );
            } else {
              // Multiple vendors — show vendor picker
              _showVendorPicker(context, vendors, canteen.name);
            }
          },
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: VendoraColors.brownMocha.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.restaurant_rounded,
                  color: VendoraColors.brownMocha, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(canteen.name, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Row(children: [
                  Container(
                    width: 8, height: 8,
                    decoration: BoxDecoration(
                      color: activeVendors > 0 ? VendoraColors.success : VendoraColors.brownTaupe,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    activeVendors > 0
                        ? '$activeVendors vendor${activeVendors > 1 ? 's' : ''} open'
                        : 'Currently closed',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: activeVendors > 0 ? VendoraColors.success : VendoraColors.brownTaupe,
                    ),
                  ),
                ]),
              ],
            )),
            if (activeVendors > 0)
              const Icon(Icons.arrow_forward_ios_rounded,
                  size: 16, color: VendoraColors.brownTaupe),
          ]),
        );
      },
    );
  }

  void _showVendorPicker(
      BuildContext context, List<VendorModel> vendors, String canteenName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: VendoraColors.creamBg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Choose Vendor', style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(canteenName, style: Theme.of(ctx).textTheme.bodyMedium),
          const SizedBox(height: 16),
          ...vendors.where((v) => v.isActive).map((v) => ListTile(
            leading: CircleAvatar(
              backgroundColor: VendoraColors.coffeePrimary.withOpacity(0.15),
              child: Text(v.name[0].toUpperCase(),
                  style: const TextStyle(
                      color: VendoraColors.coffeePrimary, fontWeight: FontWeight.bold)),
            ),
            title: Text(v.name),
            trailing: const Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: VendoraColors.brownTaupe),
            onTap: () {
              Navigator.pop(ctx);
              // change go → push
              context.push(
                '/customer/menu/${v.uid}?canteen=${Uri.encodeComponent(canteenName)}',
              );
            },
          )),
        ]),
      ),
    );
  }
}