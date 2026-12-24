import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:anonym_mobile/core/constants/app_constants.dart';
import 'package:anonym_mobile/core/theme/anonym_theme.dart';
import 'package:anonym_mobile/features/auth/presentation/providers/auth_provider.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    try {
      await ref.read(authProvider.notifier).login(
            _emailController.text,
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
                      child: const Icon(Icons.mark_chat_unread_outlined, size: 38, color: Colors.white),
                    ),
                    const SizedBox(height: 20),
                    Text('Connexion', style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark)),
                    const SizedBox(height: 8),
                    Text('Bienvenue sur ANONYM', style: GoogleFonts.inter(fontSize: 16, color: AnonymColors.textSecondaryDark)),
                    const SizedBox(height: AnonymSpacing.lg),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Email ou nom d\'utilisateur',
                        prefixIcon: Icon(Icons.alternate_email),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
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
                        suffixIcon: IconButton(
                          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Champ requis' : null,
                    ),
                    const SizedBox(height: AnonymSpacing.sm),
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
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          ref.read(authProvider.notifier).clearError();
                          context.go(AppConstants.forgotPassword);
                        },
                        child: const Text('Mot de passe oublié ?'),
                      ),
                    ),
                    const SizedBox(height: AnonymSpacing.sm),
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
                            : const Text('Se connecter', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: AnonymSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Pas de compte ? '),
                        TextButton(
                          onPressed: () {
                            ref.read(authProvider.notifier).clearError();
                            context.go(AppConstants.register);
                          },
                          child: const Text('S\'inscrire'),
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
