import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:anonym_mobile/core/constants/app_constants.dart';
import 'package:anonym_mobile/core/network/api_client.dart';
import 'package:anonym_mobile/core/providers/app_providers.dart';
import 'package:anonym_mobile/core/theme/anonym_theme.dart';
import 'package:anonym_mobile/core/utils/formatters.dart';
import 'package:anonym_mobile/data/models.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  Future<void> _copyLink(BuildContext context, String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lien copié dans le presse-papiers'), behavior: SnackBarBehavior.floating),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);

    return Scaffold(
      backgroundColor: AnonymColors.backgroundLight,
      body: SafeArea(
        child: dashboard.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _ErrorView(
            message: ApiClient.errorMessage(error),
            onRetry: () => ref.invalidate(dashboardProvider),
          ),
          data: (data) => RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(dashboardProvider);
              await ref.read(dashboardProvider.future);
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AnonymSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AnonymSpacing.sm),
                  _Header(profile: data.profile, unreadNotifications: data.unreadNotifications),
                  const SizedBox(height: AnonymSpacing.lg),
                  Row(
                    children: [
                      _StatCard(label: 'Messages reçus', value: '${data.totalMessages}', icon: Icons.inbox_outlined),
                      const SizedBox(width: AnonymSpacing.md),
                      _StatCard(label: 'Non lus', value: '${data.unreadCount}', icon: Icons.mark_unread_chat_alt_outlined),
                    ],
                  ),
                  const SizedBox(height: AnonymSpacing.lg),
                  _LinkCard(
                    link: data.link,
                    onCopy: () => _copyLink(context, data.link.linkUrl),
                    onShare: () => context.go(AppConstants.share),
                    onShareLink: () async {
                      await Clipboard.setData(ClipboardData(text: data.link.linkUrl));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Lien copié : partagez-le où vous voulez.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: AnonymSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Activité récente', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark)),
                      TextButton(
                        onPressed: () => context.go(AppConstants.messages),
                        child: const Text('Tout voir'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AnonymSpacing.sm),
                  if (data.recentMessages.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AnonymSpacing.lg),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AnonymRadius.lg),
                        boxShadow: [AnonymShadows.sm],
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.forum_outlined, size: 40, color: AnonymColors.primaryLight),
                          const SizedBox(height: AnonymSpacing.sm),
                          Text('Aucun message pour le moment', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: AnonymColors.textPrimaryDark)),
                          const SizedBox(height: 4),
                          Text(
                            'Partagez votre lien pour recevoir vos premiers messages anonymes.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(fontSize: 13, color: AnonymColors.textSecondaryDark),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AnonymRadius.lg),
                        boxShadow: [AnonymShadows.sm],
                      ),
                      child: Column(
                        children: [
                          for (int i = 0; i < data.recentMessages.length; i++) ...[
                            if (i > 0) const Divider(height: 1),
                            _RecentMessageTile(message: data.recentMessages[i]),
                          ],
                        ],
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

class _Header extends StatelessWidget {
  final UserProfile profile;
  final int unreadNotifications;
  const _Header({required this.profile, required this.unreadNotifications});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AnonymColors.primary,
            borderRadius: BorderRadius.circular(AnonymRadius.lg),
          ),
          alignment: Alignment.center,
          child: Text(
            profile.name.isNotEmpty ? profile.name[0].toUpperCase() : '?',
            style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
        const SizedBox(width: AnonymSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bonjour,', style: GoogleFonts.inter(fontSize: 15, color: AnonymColors.textSecondaryDark)),
              Text(profile.name, style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark), overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              tooltip: 'Notifications',
              onPressed: () => _openNotifications(context),
              icon: const Icon(Icons.notifications_none_rounded, color: AnonymColors.textPrimaryDark, size: 28),
            ),
            if (unreadNotifications > 0)
              Positioned(
                right: 4,
                top: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: const BoxDecoration(color: AnonymColors.error, shape: BoxShape.circle),
                  constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                  child: Text(
                    unreadNotifications > 9 ? '9+' : '$unreadNotifications',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  void _openNotifications(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _NotificationsSheet(),
    );
  }
}

class _NotificationsSheet extends ConsumerWidget {
  const _NotificationsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Notifications', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark)),
                const Spacer(),
                TextButton(
                  onPressed: () async {
                    final items = ref.read(notificationsProvider).valueOrNull ?? const <AppNotification>[];
                    final api = ref.read(apiProvider);
                    for (final n in items.where((n) => !n.isRead)) {
                      try {
                        await api.markNotificationRead(n.id);
                      } catch (_) {
                        // ignore
                      }
                    }
                    ref.invalidate(notificationsProvider);
                    ref.invalidate(unreadNotificationsProvider);
                    ref.invalidate(dashboardProvider);
                  },
                  child: const Text('Tout marquer comme lu'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.55),
              child: notifications.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(ApiClient.errorMessage(e), style: const TextStyle(color: AnonymColors.error)),
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text('Aucune notification', style: GoogleFonts.inter(color: AnonymColors.textSecondaryDark)),
                      ),
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final n = items[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AnonymColors.primary.withOpacity(n.isRead ? 0.06 : 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            n.isRead ? Icons.notifications_none : Icons.notifications_active_outlined,
                            color: AnonymColors.primary,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          n.title,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: n.isRead ? FontWeight.w500 : FontWeight.bold,
                            color: AnonymColors.textPrimaryDark,
                          ),
                        ),
                        subtitle: Text(
                          '${n.body}\n${formatRelativeTime(n.createdAt)}',
                          style: GoogleFonts.inter(fontSize: 12, color: AnonymColors.textSecondaryDark),
                        ),
                        isThreeLine: true,
                        onTap: () async {
                          if (n.isRead) return;
                          await ref.read(apiProvider).markNotificationRead(n.id);
                          ref.invalidate(notificationsProvider);
                          ref.invalidate(unreadNotificationsProvider);
                          ref.invalidate(dashboardProvider);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinkCard extends StatelessWidget {
  final AnonymousLink link;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final VoidCallback onShareLink;
  const _LinkCard({required this.link, required this.onCopy, required this.onShare, required this.onShareLink});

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
                Text('Votre lien personnel', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AnonymColors.textSecondaryDark)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: (link.isActive ? AnonymColors.success : AnonymColors.error).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AnonymRadius.full),
                  ),
                  child: Text(
                    link.isActive ? 'Actif' : 'Désactivé',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: link.isActive ? AnonymColors.success : AnonymColors.error,
                    ),
                  ),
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
                    child: const Icon(Icons.copy, size: 20, color: Colors.white),
                  ),
                ),
                const SizedBox(width: AnonymSpacing.sm),
                SizedBox(
                  width: 44,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: onShareLink,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: AnonymColors.secondary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AnonymRadius.md)),
                    ),
                    child: const Icon(Icons.ios_share, size: 20, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AnonymSpacing.sm),
            TextButton.icon(
              onPressed: onShare,
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: const Text('Créer une publication à partir d\'un message'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentMessageTile extends StatelessWidget {
  final AnonymMessage message;
  const _RecentMessageTile({required this.message});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.inbox_outlined, color: AnonymColors.primary),
      title: Text(
        message.content,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.inter(fontSize: 14, color: AnonymColors.textPrimaryDark),
      ),
      subtitle: Text(
        formatRelativeTime(message.createdAt),
        style: GoogleFonts.inter(fontSize: 12, color: AnonymColors.textSecondaryDark),
      ),
      trailing: message.isRead
          ? null
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AnonymColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AnonymRadius.full),
              ),
              child: const Text('Non lu', style: TextStyle(fontSize: 10, color: AnonymColors.primary, fontWeight: FontWeight.bold)),
            ),
      onTap: () => context.go(AppConstants.messages),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AnonymSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AnonymRadius.lg),
          boxShadow: [AnonymShadows.sm],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AnonymColors.primary, size: 24),
            const SizedBox(height: AnonymSpacing.sm),
            Text(value, style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark)),
            const SizedBox(height: AnonymSpacing.xs),
            Text(label, style: GoogleFonts.inter(fontSize: 12, color: AnonymColors.textSecondaryDark)),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 56, color: AnonymColors.error),
            const SizedBox(height: 12),
            Text('Impossible de charger vos données', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 13, color: AnonymColors.textSecondaryDark)),
            const SizedBox(height: 16),
            ElevatedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
          ],
        ),
      ),
    );
  }
}
