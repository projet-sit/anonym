import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:anonym_mobile/core/constants/app_constants.dart';
import 'package:anonym_mobile/core/theme/anonym_theme.dart';
import 'package:anonym_mobile/features/auth/presentation/providers/auth_provider.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    try {
      await ref.read(authProvider.notifier).register(
            _emailController.text,
            _usernameController.text,
            _passwordController.text,
          );
      if (mounted && ref.read(authProvider).isAuthenticated) {
        context.go(AppConstants.home);
      }
    } catch (_) {
      // L'erreur est exposée via authState.error.
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AnonymColors.backgroundLight,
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
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AnonymColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(Icons.person_add_alt_1, size: 38, color: Colors.white),
                    ),
                    const SizedBox(height: 20),
                    Text('Créer un compte', style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark)),
                    const SizedBox(height: 8),
                    Text('Rejoignez ANONYM et recevez des messages anonymes', style: GoogleFonts.inter(fontSize: 15, color: AnonymColors.textSecondaryDark), textAlign: TextAlign.center),
                    const SizedBox(height: AnonymSpacing.lg),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Champ requis';
                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) {
                          return 'Email invalide';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AnonymSpacing.md),
                    TextFormField(
                      controller: _usernameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Nom d\'utilisateur',
                        prefixIcon: Icon(Icons.person_outline),
                        helperText: '3 à 50 caractères : lettres, chiffres, underscore',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Champ requis';
                        if (!RegExp(r'^[a-zA-Z0-9_]{3,50}$').hasMatch(v.trim())) {
                          return 'Lettres, chiffres et underscore uniquement (3 à 50)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AnonymSpacing.md),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: 'Mot de passe',
                        prefixIcon: const Icon(Icons.lock_outline),
                        helperText: '8 caractères minimum',
                        suffixIcon: IconButton(
                          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Champ requis';
                        if (v.length < 8) return '8 caractères minimum';
                        return null;
                      },
                    ),
                    const SizedBox(height: AnonymSpacing.md),
                    if (authState.error != null)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: AnonymSpacing.sm),
                        padding: const EdgeInsets.all(AnonymSpacing.sm),
                        decoration: BoxDecoration(
                          color: AnonymColors.error.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(AnonymRadius.md),
                          border: Border.all(color: AnonymColors.error.withOpacity(0.3)),
                        ),
                        child: Text(
                          authState.error!,
                          style: GoogleFonts.inter(fontSize: 13, color: AnonymColors.error),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: authState.isLoading ? null : _submit,
                        child: authState.isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                              )
                            : const Text('S\'inscrire', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: AnonymSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Déjà un compte ? '),
                        TextButton(
                          onPressed: () {
                            ref.read(authProvider.notifier).clearError();
                            context.go(AppConstants.login);
                          },
                          child: const Text('Se connecter'),
                        ),
                      ],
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
