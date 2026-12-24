import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:anonym_mobile/core/constants/app_constants.dart';
import 'package:anonym_mobile/core/theme/anonym_theme.dart';
import 'package:anonym_mobile/features/auth/presentation/providers/auth_provider.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _submitted = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await ref.read(authProvider.notifier).forgotPassword(_emailController.text);
      if (mounted) setState(() => _submitted = true);
    } catch (_) {
      // Erreur exposée via authState.error
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AnonymColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Mot de passe oublié'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppConstants.login),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AnonymSpacing.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_reset, size: 64, color: AnonymColors.primary),
                    const SizedBox(height: 20),
                    Text('Réinitialisation', style: GoogleFonts.inter(fontSize: 26, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark)),
                    const SizedBox(height: 8),
                    Text('Entrez votre email pour demander la réinitialisation de votre mot de passe.', style: GoogleFonts.inter(fontSize: 15, color: AnonymColors.textSecondaryDark), textAlign: TextAlign.center),
                    const SizedBox(height: AnonymSpacing.lg),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
                    ),
                    const SizedBox(height: AnonymSpacing.md),
                    if (authState.error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AnonymSpacing.sm),
                        child: Text(authState.error!, style: const TextStyle(color: AnonymColors.error, fontSize: 13), textAlign: TextAlign.center),
                      ),
                    if (_submitted)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AnonymSpacing.md),
                        decoration: BoxDecoration(
                          color: AnonymColors.success.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(AnonymRadius.md),
                          border: Border.all(color: AnonymColors.success.withOpacity(0.4)),
                        ),
                        child: Text(
                          'Demande enregistrée. Si un compte correspond à cet email, vous recevrez les instructions dès que l\'envoi d\'emails sera activé sur cet environnement.',
                          style: GoogleFonts.inter(fontSize: 13, color: AnonymColors.textPrimaryDark),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    const SizedBox(height: AnonymSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: authState.isLoading ? null : _submit,
                        child: authState.isLoading
                            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                            : const Text('Envoyer la demande', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: AnonymSpacing.sm),
                    TextButton(
                      onPressed: () => context.go(AppConstants.login),
                      child: const Text('Retour à la connexion'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
