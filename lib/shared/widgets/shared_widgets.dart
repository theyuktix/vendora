import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';

// ── App Bar ───────────────────────────────────────────────────────────────────
class VendoraAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBack;
  const VendoraAppBar({super.key, required this.title, this.actions, this.showBack = true});

  @override
  Widget build(BuildContext context) => AppBar(
    title: Text(title),
    actions: actions,
    leading: showBack && Navigator.canPop(context)
        ? IconButton(icon: const Icon(Icons.arrow_back_ios_rounded), onPressed: () => Navigator.pop(context))
        : null,
  );

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

// ── Button ────────────────────────────────────────────────────────────────────
class VendoraButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool outlined;
  final Color? bgColor;

  const VendoraButton({super.key, required this.label, this.onPressed,
    this.isLoading = false, this.icon, this.outlined = false, this.bgColor});

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(width: 20, height: 20,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
        : Row(mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
      Text(label),
    ]);

    if (outlined) return OutlinedButton(onPressed: onPressed, child: child);
    return ElevatedButton(
      onPressed: onPressed,
      style: bgColor != null ? ElevatedButton.styleFrom(backgroundColor: bgColor) : null,
      child: child,
    );
  }
}

// ── Card ──────────────────────────────────────────────────────────────────────
class VendoraCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets? padding;
  final Color? color;
  const VendoraCard({super.key, required this.child, this.onTap, this.padding, this.color});

  @override
  Widget build(BuildContext context) => Card(
    color: color,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(padding: padding ?? const EdgeInsets.all(16), child: child),
    ),
  );
}

// ── Status Badge ──────────────────────────────────────────────────────────────
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const StatusBadge({super.key, required this.label, required this.color});

  factory StatusBadge.fromStatus(String status) {
    switch (status) {
      case 'ACCEPTED':  return StatusBadge(label: 'Accepted',  color: VendoraColors.info);
      case 'COMPLETED': return StatusBadge(label: 'Completed', color: VendoraColors.success);
      case 'REJECTED':  return StatusBadge(label: 'Rejected',  color: VendoraColors.error);
      default:          return StatusBadge(label: 'Pending',   color: VendoraColors.warning);
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withOpacity(0.15),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(0.5)),
    ),
    child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
  );
}

// ── Loading ───────────────────────────────────────────────────────────────────
class VendoraLoader extends StatelessWidget {
  final String? message;
  const VendoraLoader({super.key, this.message});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      CircularProgressIndicator(color: VendoraColors.coffeePrimary),
      if (message != null) ...[
        const SizedBox(height: 12),
        Text(message!, style: Theme.of(context).textTheme.bodyMedium),
      ],
    ]),
  );
}

// ── Empty State ───────────────────────────────────────────────────────────────
class VendoraEmpty extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;
  const VendoraEmpty({super.key, required this.icon, required this.title, this.subtitle, this.action});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 64, color: VendoraColors.brownTaupe),
        const SizedBox(height: 16),
        Text(title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
        ],
        if (action != null) ...[const SizedBox(height: 24), action!],
      ]).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),
    ),
  );
}