import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/shared_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      final userModel = await ref.read(authServiceProvider)
          .signIn(_emailCtrl.text.trim(), _passCtrl.text);
      if (!mounted) return;

      if (userModel == null) {
        setState(() {
          _error = 'Account not found. Contact your administrator.';
          _loading = false;
        });
        return;
      }

      if (userModel.isVendor) {
        final vendor = await ref.read(firestoreServiceProvider).getVendor(userModel.uid);
        if (vendor != null && !vendor.isActive) {
          await ref.read(authServiceProvider).signOut();
          setState(() {
            _error = 'Your account has been suspended.';
            _loading = false;
          });
          return;
        }
      }

      if (userModel.isAdmin)       context.go('/admin');
      else if (userModel.isVendor) context.go('/vendor');
      else                         context.go('/customer');
    } catch (e) {
      setState(() { _error = _mapError(e.toString()); _loading = false; });
    }
  }

  String _mapError(String e) {
    if (e.contains('invalid-credential') ||
        e.contains('user-not-found') ||
        e.contains('wrong-password'))
      return 'Invalid email or password.';
    if (e.contains('network'))          return 'No internet connection.';
    if (e.contains('too-many-requests')) return 'Too many attempts. Try again later.';
    return 'Login failed. Please try again.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VendoraColors.brownDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),

              // Logo row
              Row(children: [
                const Icon(Icons.coffee_rounded, color: VendoraColors.beige, size: 34),
                const SizedBox(width: 12),
                Text('Vendora', style: GoogleFonts.playfairDisplay(
                    color: VendoraColors.beige,
                    fontSize: 30,
                    fontWeight: FontWeight.bold)),
              ]).animate().fadeIn().slideX(begin: -0.2),

              const SizedBox(height: 8),

              Text('Welcome back', style: GoogleFonts.lato(
                  color: VendoraColors.brownTaupe,
                  fontSize: 15,
                  letterSpacing: 0.4),
              ).animate(delay: 150.ms).fadeIn(),

              const SizedBox(height: 40),

              // Form card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                    color: VendoraColors.creamBg,
                    borderRadius: BorderRadius.circular(24)),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Sign In', style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 24),

                      // Email
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (v) => v == null || v.isEmpty
                            ? 'Required'
                            : !v.contains('@')
                            ? 'Invalid email'
                            : null,
                      ),
                      const SizedBox(height: 14),

                      // Password
                      TextFormField(
                        controller: _passCtrl,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _login(),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            icon: Icon(_obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined),
                            color: VendoraColors.brownMocha,
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) =>
                        v == null || v.length < 6 ? 'Min 6 characters' : null,
                      ),

                      // Error box
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                              color: VendoraColors.error.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: VendoraColors.error.withOpacity(0.3))),
                          child: Row(children: [
                            const Icon(Icons.error_outline,
                                color: VendoraColors.error, size: 18),
                            const SizedBox(width: 8),
                            Expanded(child: Text(_error!,
                                style: const TextStyle(
                                    color: VendoraColors.error, fontSize: 13))),
                          ]),
                        ),
                      ],

                      const SizedBox(height: 24),

                      // Sign In button
                      SizedBox(
                        height: 50,
                        child: VendoraButton(
                          label: 'Sign In',
                          isLoading: _loading,
                          onPressed: _loading ? null : _login,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Forgot password
                      Center(
                        child: TextButton(
                          onPressed: _showForgotPassword,
                          child: const Text('Forgot Password?',
                              style: TextStyle(color: VendoraColors.brownMocha)),
                        ),
                      ),

                      const Divider(height: 24),

                      // ── Sign Up link ──────────────────────────────────────
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text("Don't have an account? ",
                            style: Theme.of(context).textTheme.bodyMedium),
                        GestureDetector(
                          onTap: () => context.go('/register'),
                          child: const Text('Sign Up',
                              style: TextStyle(
                                color: VendoraColors.coffeePrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              )),
                        ),
                      ]),
                    ],
                  ),
                ),
              ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.15),

              const SizedBox(height: 24),

              Center(
                child: Text(
                  'Vendor & admin accounts are managed\nby your institution.',
                  style: GoogleFonts.lato(
                      color: VendoraColors.brownTaupe, fontSize: 12),
                  textAlign: TextAlign.center,
                ).animate(delay: 400.ms).fadeIn(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showForgotPassword() {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: VendoraColors.creamBg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Reset Password',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Enter your email to receive a reset link.',
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 20),
            VendoraButton(
              label: 'Send Reset Link',
              onPressed: () async {
                try {
                  await ref
                      .read(authServiceProvider)
                      .sendPasswordReset(ctrl.text.trim());
                  if (!mounted) return;
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Reset link sent! Check your email.')));
                } catch (_) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Failed. Check the email address.')));
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}