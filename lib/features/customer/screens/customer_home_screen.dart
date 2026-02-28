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

class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.read(authServiceProvider).currentUser?.uid ?? '';
    final fs  = ref.read(firestoreServiceProvider);

    return Scaffold(
      backgroundColor: VendoraColors.creamBg,
      appBar: AppBar(
        backgroundColor: VendoraColors.brownDark,
        automaticallyImplyLeading: false,
        title: Text('Vendora', style: GoogleFonts.playfairDisplay(
            color: VendoraColors.beige, fontWeight: FontWeight.bold, fontSize: 20)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: VendoraColors.beige),
            onPressed: () async {
              await ref.read(authServiceProvider).signOut();
              context.go('/login');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting banner
            FutureBuilder<Map<String, dynamic>?>(
              future: fs.getCustomerProfile(uid),
              builder: (_, snap) {
                final name = snap.data?['name'] ?? 'there';
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [VendoraColors.brownDark, VendoraColors.mocaBrown],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Hey, $name!', style: GoogleFonts.playfairDisplay(
                        color: VendoraColors.beige, fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('What are you craving today?', style: GoogleFonts.lato(
                        color: VendoraColors.brownTaupe, fontSize: 13)),
                  ]),
                ).animate().fadeIn().slideY(begin: -0.1);
              },
            ),

            const SizedBox(height: 24),
            Text('Select Your College', style: Theme.of(context).textTheme.titleLarge)
                .animate(delay: 100.ms).fadeIn(),
            const SizedBox(height: 4),
            Text('Choose your college to browse canteens',
                style: Theme.of(context).textTheme.bodyMedium)
                .animate(delay: 150.ms).fadeIn(),
            const SizedBox(height: 16),

            // College list
            StreamBuilder<List<CollegeModel>>(
              stream: fs.watchColleges(activeOnly: true),
              builder: (_, snap) {
                if (!snap.hasData) return const VendoraLoader(message: 'Loading colleges...');
                final colleges = snap.data!;
                if (colleges.isEmpty) return const VendoraEmpty(
                  icon: Icons.school_rounded,
                  title: 'No Colleges Available',
                  subtitle: 'Check back later.',
                );
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: colleges.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final college = colleges[i];
                    return VendoraCard(
                      onTap: () => context.push(
                        '/customer/canteens/${college.id}?name=${Uri.encodeComponent(college.name)}',
                      ),
                      child: Row(children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: VendoraColors.coffeePrimary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.school_rounded,
                              color: VendoraColors.coffeePrimary, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(college.name, style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 2),
                            Text(college.city, style: Theme.of(context).textTheme.bodySmall),
                          ],
                        )),
                        const Icon(Icons.arrow_forward_ios_rounded,
                            size: 16, color: VendoraColors.brownTaupe),
                      ]),
                    ).animate(delay: Duration(milliseconds: 100 + i * 80)).fadeIn().slideX(begin: 0.1);
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}