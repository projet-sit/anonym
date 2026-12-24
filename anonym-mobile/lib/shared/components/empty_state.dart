import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:anonym_mobile/core/theme/anonym_theme.dart';

/// Page d'état vide
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;
  final String? actionLabel;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
    this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AnonymSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AnonymColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 56, color: AnonymColors.primary.withOpacity(0.5)),
            ),
            const SizedBox(height: AnonymSpacing.lg),
            Text(title, style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark)),
            const SizedBox(height: AnonymSpacing.sm),
            Text(subtitle, style: GoogleFonts.inter(fontSize: 14, color: AnonymColors.textSecondaryDark), textAlign: TextAlign.center),
            if (action != null) ...[
              const SizedBox(height: AnonymSpacing.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
