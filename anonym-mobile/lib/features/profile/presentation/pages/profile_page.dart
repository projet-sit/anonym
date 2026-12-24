import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:anonym_mobile/core/constants/app_constants.dart';
import 'package:anonym_mobile/core/network/api_client.dart';
import 'package:anonym_mobile/core/providers/app_providers.dart';
import 'package:anonym_mobile/core/theme/anonym_theme.dart';
import 'package:anonym_mobile/core/utils/formatters.dart';
import 'package:anonym_mobile/data/models.dart';
import 'package:anonym_mobile/features/auth/presentation/providers/auth_provider.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  bool _togglingLink = false;

  Future<void> _copyLink(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lien copié dans le presse-papiers'), behavior: SnackBarBehavior.floating),
      );
    }
  }

  Future<void> _toggleLink(bool active) async {
    if (_togglingLink) return;
    setState(() => _togglingLink = true);
    try {
      final updated = await ref.read(apiProvider).setLinkActive(active);
      ref.invalidate(linkProvider);
      ref.invalidate(dashboardProvider);
      ref.invalidate(profileProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(updated.isActive ? 'Lien réactivé : vous pouvez recevoir des messages.' : 'Lien désactivé : plus aucun message ne peut être envoyé.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ApiClient.errorMessage(e)), behavior: SnackBarBehavior.floating),
        );
      }
    } finally {
      if (mounted) setState(() => _togglingLink = false);
    }
  }

  Future<void> _editProfile(UserProfile profile) async {
    final nameController = TextEditingController(text: profile.displayName ?? '');
    final bioController = TextEditingController(text: profile.biography ?? '');
    final avatarController = TextEditingController(text: profile.avatarUrl ?? '');
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Modifier le profil'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    maxLength: 100,
                    decoration: const InputDecoration(labelText: 'Nom affiché', prefixIcon: Icon(Icons.badge_outlined)),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: bioController,
                    maxLength: 500,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Bio', prefixIcon: Icon(Icons.notes_outlined), alignLabelWithHint: true),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: avatarController,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(labelText: 'URL de l\'avatar (optionnel)', prefixIcon: Icon(Icons.image_outlined)),
                    validator: (v) {
                      final value = v?.trim() ?? '';
                      if (value.isEmpty) return null;
                      final uri = Uri.tryParse(value);
                      if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
                        return 'URL http(s) valide requise';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(dialogContext, true);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );

    if (saved == true && mounted) {
      try {
        await ref.read(apiProvider).updateProfile(
              displayName: nameController.text.trim(),
              biography: bioController.text.trim(),
              avatarUrl: avatarController.text.trim().isEmpty ? null : avatarController.text.trim(),
            );
        ref.invalidate(profileProvider);
        ref.invalidate(dashboardProvider);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profil mis à jour'), behavior: SnackBarBehavior.floating),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(ApiClient.errorMessage(e)), behavior: SnackBarBehavior.floating),
          );
        }
      }
    }
    nameController.dispose();
    bioController.dispose();
    avatarController.dispose();
  }

  void _showQrCode(AnonymousLink link) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('QR Code de votre lien'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: QrImageView(
                data: link.linkUrl,
                size: 220,
                backgroundColor: Colors.white,
                eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AnonymColors.primary),
                dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: AnonymColors.textPrimaryDark),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              link.linkUrl,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 12, color: AnonymColors.textSecondaryDark),
            ),
            const SizedBox(height: 8),
            Text(
              'Scannez ce code pour envoyer un message anonyme. L\'aperçu peut être enregistré en capture d\'écran ; l\'export PNG direct arrive bientôt.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 11.5, color: AnonymColors.textSecondaryDark),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: link.linkUrl));
              Navigator.pop(dialogContext);
            },
            child: const Text('Copier le lien'),
          ),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Fermer')),
        ],
      ),
    );
  }

  void _showPremium() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _PremiumSheet(),
    );
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text('Vous devrez vous reconnecter pour accéder à vos messages.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Annuler')),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Déconnexion')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(authProvider.notifier).logout();
    if (mounted) context.go(AppConstants.login);
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    final linkAsync = ref.watch(linkProvider);

    return Scaffold(
      backgroundColor: AnonymColors.backgroundLight,
      appBar: AppBar(
        title: Text('Profil', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: () {
              ref.invalidate(profileProvider);
              ref.invalidate(linkProvider);
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: profileAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 52, color: AnonymColors.error),
                  const SizedBox(height: 12),
                  Text(ApiClient.errorMessage(e), textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      ref.invalidate(profileProvider);
                      ref.invalidate(linkProvider);
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ],
              ),
            ),
          ),
          data: (profile) => RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(profileProvider);
              ref.invalidate(linkProvider);
              await ref.read(profileProvider.future);
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AnonymSpacing.md),
              child: Column(
                children: [
                  const SizedBox(height: AnonymSpacing.sm),
                  _Avatar(profile: profile),
                  const SizedBox(height: AnonymSpacing.md),
                  Text(profile.name, style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark)),
                  const SizedBox(height: 2),
                  Text('@${profile.username}', style: GoogleFonts.inter(fontSize: 15, color: AnonymColors.textSecondaryDark)),
                  if (profile.biography != null && profile.biography!.trim().isNotEmpty) ...[
                    const SizedBox(height: AnonymSpacing.sm),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        profile.biography!.trim(),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(fontSize: 14, height: 1.4, color: AnonymColors.textPrimaryDark),
                      ),
                    ),
                  ],
                  const SizedBox(height: AnonymSpacing.xs),
                  Text(
                    'Membre ANONYM depuis ${formatMonthYear(profile.createdAt)}',
                    style: GoogleFonts.inter(fontSize: 12.5, color: AnonymColors.textSecondaryDark),
                  ),
                  const SizedBox(height: AnonymSpacing.lg),
                  linkAsync.when(
                    loading: () => const Card(
                      child: Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
                    ),
                    error: (e, _) => Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text('Lien indisponible : ${ApiClient.errorMessage(e)}', style: const TextStyle(color: AnonymColors.error)),
                      ),
                    ),
                    data: (link) => _LinkCard(
                      link: link,
                      busy: _togglingLink,
                      onCopy: () => _copyLink(link.linkUrl),
                      onShowQr: () => _showQrCode(link),
                      onToggle: _toggleLink,
                    ),
                  ),
                  const SizedBox(height: AnonymSpacing.lg),
                  _ProfileAction(icon: Icons.edit_outlined, title: 'Modifier le profil', color: AnonymColors.textPrimaryDark, onTap: () => _editProfile(profile)),
                  _ProfileAction(
                    icon: Icons.workspace_premium_outlined,
                    title: 'Premium',
                    color: AnonymColors.secondary,
                    onTap: _showPremium,
                  ),
                  _ProfileAction(
                    icon: Icons.logout_rounded,
                    title: 'Déconnexion',
                    color: AnonymColors.error,
                    onTap: _logout,
                  ),
                  const SizedBox(height: AnonymSpacing.lg),
                  Text(
                    'ANONYM v${AppConstants.appVersion} — aucun expéditeur n\'est identifié, votre anonymat est protégé.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(fontSize: 11.5, color: AnonymColors.textSecondaryDark),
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

class _Avatar extends StatelessWidget {
  final UserProfile profile;
  const _Avatar({required this.profile});

  @override
  Widget build(BuildContext context) {
    final avatarUrl = profile.avatarUrl?.trim();
    final fallback = Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(color: AnonymColors.primary.withOpacity(0.1), shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        profile.name.isNotEmpty ? profile.name[0].toUpperCase() : '?',
        style: GoogleFonts.inter(fontSize: 40, fontWeight: FontWeight.bold, color: AnonymColors.primary),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AnonymColors.primary.withOpacity(0.25), width: 2),
      ),
      child: avatarUrl != null && avatarUrl.isNotEmpty
          ? ClipOval(
              child: Image.network(
                avatarUrl,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallback,
              ),
            )
          : fallback,
    );
  }
}

class _LinkCard extends StatelessWidget {
  final AnonymousLink link;
  final bool busy;
  final VoidCallback onCopy;
  final VoidCallback onShowQr;
  final ValueChanged<bool> onToggle;

  const _LinkCard({required this.link, required this.busy, required this.onCopy, required this.onShowQr, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AnonymSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.link, color: AnonymColors.primary, size: 20),
                const SizedBox(width: AnonymSpacing.sm),
                Text('Lien personnel', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: AnonymColors.textPrimaryDark)),
                const Spacer(),
                Text(
                  link.isActive ? 'Actif' : 'Désactivé',
                  style: GoogleFonts.inter(fontSize: 12, color: link.isActive ? AnonymColors.success : AnonymColors.error, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 4),
                Switch(
                  value: link.isActive,
                  activeThumbColor: AnonymColors.primary,
                  onChanged: busy ? null : onToggle,
                ),
              ],
            ),
            const SizedBox(height: AnonymSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(AnonymSpacing.md),
                    decoration: BoxDecoration(
                      color: AnonymColors.backgroundLight,
                      borderRadius: BorderRadius.circular(AnonymRadius.md),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Text(
                      link.linkUrl,
                      style: GoogleFonts.inter(fontSize: 13, color: AnonymColors.textSecondaryDark),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: AnonymSpacing.sm),
                SizedBox(
                  width: 44,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: onCopy,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: AnonymColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AnonymRadius.md)),
                    ),
                    child: const Icon(Icons.copy, size: 19, color: Colors.white),
                  ),
                ),
                const SizedBox(width: AnonymSpacing.sm),
                SizedBox(
                  width: 44,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: onShowQr,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: AnonymColors.secondary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AnonymRadius.md)),
                    ),
                    child: const Icon(Icons.qr_code_2, size: 20, color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;
  const _ProfileAction({required this.icon, required this.title, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AnonymRadius.md)),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w500, color: color)),
        trailing: const Icon(Icons.chevron_right, color: AnonymColors.textSecondaryDark),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AnonymRadius.md)),
        onTap: onTap,
      ),
    );
  }
}

class _PremiumSheet extends ConsumerStatefulWidget {
  const _PremiumSheet();

  @override
  ConsumerState<_PremiumSheet> createState() => _PremiumSheetState();
}

class _PremiumSheetState extends ConsumerState<_PremiumSheet> {
  String _provider = 'MTN';
  final TextEditingController _phoneController = TextEditingController();
  bool _submitting = false;
  String? _resultMessage;
  bool _resultOk = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _subscribe(SubscriptionPlan plan) async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty || phone.length < 8) {
      setState(() {
        _resultOk = false;
        _resultMessage = 'Veuillez saisir un numéro Mobile Money valide.';
      });
      return;
    }
    setState(() {
      _submitting = true;
      _resultMessage = null;
    });
    final result = await ref.read(apiProvider).initiatePayment(
          provider: _provider,
          phoneNumber: phone,
          amount: plan.price,
        );
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _resultOk = result.ok;
      _resultMessage = result.ok
          ? result.message
          : '${result.message} (code ${result.statusCode ?? 'réseau'})';
    });
  }

  @override
  Widget build(BuildContext context) {
    final plansAsync = ref.watch(plansProvider);
    final subscriptionAsync = ref.watch(subscriptionProvider);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.workspace_premium_rounded, color: AnonymColors.secondary, size: 28),
                  const SizedBox(width: 10),
                  Text('ANONYM Premium', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark)),
                  const Spacer(),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const SizedBox(height: 4),
              subscriptionAsync.when(
                loading: () => const SizedBox(height: 18),
                error: (_, __) => const SizedBox.shrink(),
                data: (sub) => Text(
                  'Forfait actuel : ${sub.plan.toUpperCase()} (${sub.status})',
                  style: GoogleFonts.inter(fontSize: 13, color: AnonymColors.textSecondaryDark),
                ),
              ),
              const SizedBox(height: 16),
              plansAsync.when(
                loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
                error: (e, _) => Text('Forfaits indisponibles : ${ApiClient.errorMessage(e)}', style: const TextStyle(color: AnonymColors.error)),
                data: (plans) => Column(
                  children: [
                    for (final plan in plans)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AnonymColors.backgroundLight,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: plan.id.toLowerCase() == 'premium' ? AnonymColors.primary : const Color(0xFFE2E8F0),
                            width: plan.id.toLowerCase() == 'premium' ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(plan.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark)),
                                const Spacer(),
                                Text(
                                  plan.price == 0 ? 'Gratuit' : formatPrice(plan.price, plan.currency),
                                  style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: AnonymColors.primary),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            for (final feature in plan.features)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.check_circle_outline, size: 16, color: AnonymColors.success),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(feature, style: GoogleFonts.inter(fontSize: 13, color: AnonymColors.textPrimaryDark))),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(height: 24),
              Text('Paiement Mobile Money', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('MTN MoMo'),
                      selected: _provider == 'MTN',
                      onSelected: (_) => setState(() => _provider = 'MTN'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Moov Money'),
                      selected: _provider == 'MOOV',
                      onSelected: (_) => setState(() => _provider = 'MOOV'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Numéro Mobile Money', prefixIcon: Icon(Icons.phone_android)),
              ),
              const SizedBox(height: 12),
              plansAsync.maybeWhen(
                data: (plans) {
                  final premium = plans.where((p) => p.id.toLowerCase() == 'premium' && p.price > 0).toList();
                  if (premium.isEmpty) return const SizedBox.shrink();
                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _submitting ? null : () => _subscribe(premium.first),
                      icon: _submitting
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
                          : const Icon(Icons.lock_outline),
                      label: Text('Payer ${formatPrice(premium.first.price, premium.first.currency)} avec $_provider'),
                    ),
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),
              if (_resultMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (_resultOk ? AnonymColors.success : AnonymColors.warning).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: (_resultOk ? AnonymColors.success : AnonymColors.warning).withOpacity(0.4)),
                  ),
                  child: Text(
                    _resultMessage!,
                    style: GoogleFonts.inter(fontSize: 13, color: AnonymColors.textPrimaryDark),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                'Le paiement Mobile Money est désactivé tant que les clés API MTN/Moov ne sont pas configurées sur le serveur. Aucun paiement n\'est simulé ni facturé.',
                style: GoogleFonts.inter(fontSize: 11.5, color: AnonymColors.textSecondaryDark),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
