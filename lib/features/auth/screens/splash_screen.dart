import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_theme.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2000));
    if (!mounted) return;

    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) { context.go('/login'); return; }

    final userModel = await ref.read(firestoreServiceProvider).getUser(user.uid);
    if (!mounted) return;

    if (userModel == null)        { context.go('/login');    return; }
    if (userModel.isAdmin)        { context.go('/admin');    return; }
    if (userModel.isVendor)       { context.go('/vendor');   return; }
    context.go('/customer');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VendoraColors.brownDark,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                color: VendoraColors.coffeePrimary.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: VendoraColors.brownTaupe, width: 1.5),
              ),
              child: const Icon(Icons.coffee_rounded, size: 52, color: VendoraColors.beige),
            ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack).fadeIn(),

            const SizedBox(height: 24),

            Text('Vendora',
              style: GoogleFonts.playfairDisplay(
                  color: VendoraColors.splashBeige, fontSize: 42, fontWeight: FontWeight.bold),
            ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.3),

            const SizedBox(height: 6),

            Text('Campus Food, Simplified',
              style: GoogleFonts.lato(color: VendoraColors.brownTaupe, fontSize: 13, letterSpacing: 2),
            ).animate(delay: 500.ms).fadeIn(),

            const SizedBox(height: 60),

            SizedBox(width: 28, height: 28,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: VendoraColors.brownTaupe.withOpacity(0.6)),
            ).animate(delay: 800.ms).fadeIn(),
          ],
        ),
      ),
    );
  }
}