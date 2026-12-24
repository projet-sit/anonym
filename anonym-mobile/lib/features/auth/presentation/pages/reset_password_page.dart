import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:anonym_mobile/core/theme/anonym_theme.dart';
import 'package:anonym_mobile/features/auth/presentation/providers/auth_provider.dart';

class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AnonymColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Nouveau mot de passe'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AnonymSpacing.md),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.key, size: 64, color: AnonymColors.primary),
                  const SizedBox(height: 24),
                  Text('Nouveau mot de passe', style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark)),
                  const SizedBox(height: 8),
                  Text('Choisissez un nouveau mot de passe sécurisé', style: GoogleFonts.inter(fontSize: 16, color: AnonymColors.textSecondaryDark), textAlign: TextAlign.center),
                  const SizedBox(height: AnonymSpacing.lg),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Nouveau mot de passe',
                      prefixIcon: Icon(Icons.lock),
                    ),
                    validator: (v) => (v == null || v.length < 8) ? '8 caractères minimum' : null,
                  ),
                  const SizedBox(height: AnonymSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: authState.isLoading ? null : () {
                        if (_formKey.currentState!.validate()) {
                          // TODO: Appel API reset password
                        }
                      },
                      child: const Text('Réinitialiser', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
