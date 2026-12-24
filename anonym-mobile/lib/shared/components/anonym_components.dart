import 'package:flutter/material.dart';
import 'package:anonym_mobile/core/theme/anonym_theme.dart';

/// Bouton ANONYM réutilisable (primary, secondary, outline, ghost)
class AnonymButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AnonymButtonVariant variant;
  final bool isLoading;
  final IconData? icon;

  const AnonymButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = AnonymButtonVariant.primary,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;

    switch (variant) {
      case AnonymButtonVariant.primary:
        return SizedBox(
          height: 56,
          child: ElevatedButton.icon(
            onPressed: effectiveOnPressed,
            icon: icon != null ? Icon(icon, size: 20) : const SizedBox.shrink(),
            label: isLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AnonymColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AnonymRadius.md)),
            ),
          ),
        );
      case AnonymButtonVariant.secondary:
        return SizedBox(
          height: 56,
          child: ElevatedButton.icon(
            onPressed: effectiveOnPressed,
            icon: icon != null ? Icon(icon, size: 20) : const SizedBox.shrink(),
            label: isLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AnonymColors.secondary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AnonymRadius.md)),
            ),
          ),
        );
      case AnonymButtonVariant.outline:
        return SizedBox(
          height: 56,
          child: OutlinedButton.icon(
            onPressed: effectiveOnPressed,
            icon: icon != null ? Icon(icon, size: 20) : const SizedBox.shrink(),
            label: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AnonymColors.primary)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AnonymColors.primary,
              side: const BorderSide(color: AnonymColors.primary),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AnonymRadius.md)),
            ),
          ),
        );
      case AnonymButtonVariant.ghost:
        return TextButton.icon(
          onPressed: effectiveOnPressed,
          icon: icon != null ? Icon(icon, size: 18) : const SizedBox.shrink(),
          label: Text(text, style: const TextStyle(fontSize: 14, color: AnonymColors.textSecondaryDark)),
        );
    }
  }
}

enum AnonymButtonVariant { primary, secondary, outline, ghost }

/// Carte ANONYM réutilisable avec ombre et rayon
class AnonymCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool elevated;

  const AnonymCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AnonymSpacing.md),
    this.elevated = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: elevated ? 2 : 0,
      shadowColor: elevated ? const Color(0x1A000000) : Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AnonymRadius.lg)),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Champ de texte ANONYM avec icône et validation
class AnonymTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final int maxLines;

  const AnonymTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        suffixIcon: suffixIcon,
      ),
    );
  }
}
