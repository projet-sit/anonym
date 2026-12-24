import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:anonym_mobile/core/constants/app_constants.dart';
import 'package:anonym_mobile/core/network/api_client.dart';
import 'package:anonym_mobile/core/providers/app_providers.dart';
import 'package:anonym_mobile/core/theme/anonym_theme.dart';
import 'package:anonym_mobile/core/utils/formatters.dart';
import 'package:anonym_mobile/data/models.dart';

class MessagesPage extends ConsumerStatefulWidget {
  const MessagesPage({super.key});

  @override
  ConsumerState<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends ConsumerState<MessagesPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(messagesProvider);
      if (!state.initialized && !state.isLoading) {
        ref.read(messagesProvider.notifier).load();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(messagesProvider.notifier).loadMore();
    }
  }

  Future<void> _refreshDependencies() async {
    ref.invalidate(dashboardProvider);
    ref.invalidate(unreadNotificationsProvider);
  }

  Future<void> _openMessage(AnonymMessage message) async {
    final notifier = ref.read(messagesProvider.notifier);
    if (!message.isRead) {
      try {
        await notifier.markRead(message);
        ref.invalidate(dashboardProvider);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(ApiClient.errorMessage(e)), behavior: SnackBarBehavior.floating),
          );
        }
      }
    }
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _MessageDetailSheet(message: message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(messagesProvider);

    ref.listen<MessagesState>(messagesProvider, (previous, next) {
      if (!next.initialized && !next.isLoading) {
        Future.microtask(() => ref.read(messagesProvider.notifier).load());
      }
    });

    return Scaffold(
      backgroundColor: AnonymColors.backgroundLight,
      appBar: AppBar(
        title: Text('Messages', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: () {
              ref.read(messagesProvider.notifier).load(refresh: true);
              ref.invalidate(dashboardProvider);
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AnonymSpacing.md, AnonymSpacing.sm, AnonymSpacing.md, 0),
              child: Row(
                children: [
                  _filterChip('Tous', MessageFilter.all, state.filter),
                  const SizedBox(width: 8),
                  _filterChip('Non lus', MessageFilter.unread, state.filter),
                  const SizedBox(width: 8),
                  _filterChip('Lus', MessageFilter.read, state.filter),
                  const Spacer(),
                  if (state.initialized)
                    Text(
                      '${state.totalElements} message${state.totalElements > 1 ? 's' : ''}',
                      style: GoogleFonts.inter(fontSize: 12, color: AnonymColors.textSecondaryDark),
                    ),
                ],
              ),
            ),
            Expanded(child: _buildBody(state)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(MessagesState state) {
    if (!state.initialized || (state.isLoading && state.items.isEmpty)) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null && state.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 52, color: AnonymColors.error),
              const SizedBox(height: 12),
              Text(state.error!, textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 14)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => ref.read(messagesProvider.notifier).load(),
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }
    if (state.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => ref.read(messagesProvider.notifier).load(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.12),
            Icon(Icons.mark_email_read_outlined, size: 72, color: AnonymColors.primary.withOpacity(0.35)),
            const SizedBox(height: 16),
            Text(
              state.filter == MessageFilter.unread
                  ? 'Aucun message non lu'
                  : state.filter == MessageFilter.read
                      ? 'Aucun message lu pour le moment'
                      : 'Aucun message pour le moment',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Partagez votre lien personnel pour recevoir des messages anonymes.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 13, color: AnonymColors.textSecondaryDark),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: OutlinedButton.icon(
                onPressed: () => context.go(AppConstants.home),
                icon: const Icon(Icons.link),
                label: const Text('Voir mon lien'),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(messagesProvider.notifier).load(),
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        itemCount: state.items.length + (state.hasMore || state.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= state.items.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))),
            );
          }
          final message = state.items[index];
          return _MessageCard(
            message: message,
            onTap: () => _openMessage(message),
            onShare: () => context.go('${AppConstants.share}?messageId=${message.id}'),
            onReport: () => _reportDialog(message),
            onDelete: () => _deleteDialog(message),
          );
        },
      ),
    );
  }

  Widget _filterChip(String label, MessageFilter value, MessageFilter current) {
    final selected = value == current;
    return ChoiceChip(
      label: Text(label, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
      selected: selected,
      onSelected: (_) => ref.read(messagesProvider.notifier).setFilter(value),
      selectedColor: AnonymColors.primary.withOpacity(0.12),
      backgroundColor: Colors.white,
      showCheckmark: false,
      labelStyle: TextStyle(
        color: selected ? AnonymColors.primary : AnonymColors.textSecondaryDark,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AnonymRadius.full),
        side: BorderSide(color: selected ? AnonymColors.primary : const Color(0xFFE2E8F0)),
      ),
    );
  }

  Future<void> _reportDialog(AnonymMessage message) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Signaler ce message'),
        content: TextField(
          controller: reasonController,
          maxLength: 500,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Motif du signalement',
            hintText: 'Ex. contenu haineux, harcèlement, spam…',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Annuler')),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Signaler')),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      reasonController.dispose();
      return;
    }
    final reason = reasonController.text.trim();
    reasonController.dispose();
    try {
      await ref.read(messagesProvider.notifier).report(message, reason.isEmpty ? 'Signalement sans motif' : reason);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Message signalé. Notre équipe de modération va l\'examiner.'), behavior: SnackBarBehavior.floating),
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

  Future<void> _deleteDialog(AnonymMessage message) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer ce message ?'),
        content: const Text('Le message sera retiré de votre boîte de réception.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AnonymColors.error),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(messagesProvider.notifier).delete(message);
      await _refreshDependencies();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Message supprimé'), behavior: SnackBarBehavior.floating),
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
}

class _MessageCard extends StatelessWidget {
  final AnonymMessage message;
  final VoidCallback onTap;
  final VoidCallback onShare;
  final VoidCallback onReport;
  final VoidCallback onDelete;

  const _MessageCard({
    required this.message,
    required this.onTap,
    required this.onShare,
    required this.onReport,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AnonymSpacing.md, vertical: 6),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AnonymRadius.lg),
        elevation: 0,
        shadowColor: const Color(0x14000000),
        child: InkWell(
          borderRadius: BorderRadius.circular(AnonymRadius.lg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AnonymSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AnonymColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.message_outlined, color: AnonymColors.primary, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            message.senderSignature != null && message.senderSignature!.isNotEmpty
                                ? 'Signé : ${message.senderSignature}'
                                : 'Anonyme',
                            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AnonymColors.textSecondaryDark),
                          ),
                          Text(
                            formatRelativeTime(message.createdAt),
                            style: GoogleFonts.inter(fontSize: 11, color: AnonymColors.textSecondaryDark),
                          ),
                        ],
                      ),
                    ),
                    if (!message.isRead)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AnonymColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AnonymRadius.full),
                        ),
                        child: const Text('Non lu', style: TextStyle(fontSize: 10, color: AnonymColors.primary, fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  message.content,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    height: 1.35,
                    color: AnonymColors.textPrimaryDark,
                    fontWeight: message.isRead ? FontWeight.w400 : FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      tooltip: 'Partager',
                      icon: const Icon(Icons.ios_share, size: 19, color: AnonymColors.textSecondaryDark),
                      onPressed: onShare,
                    ),
                    IconButton(
                      tooltip: 'Signaler',
                      icon: const Icon(Icons.flag_outlined, size: 19, color: AnonymColors.error),
                      onPressed: onReport,
                    ),
                    IconButton(
                      tooltip: 'Supprimer',
                      icon: const Icon(Icons.delete_outline, size: 19, color: AnonymColors.error),
                      onPressed: onDelete,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MessageDetailSheet extends ConsumerWidget {
  final AnonymMessage message;
  const _MessageDetailSheet({required this.message});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    message.senderSignature != null && message.senderSignature!.isNotEmpty
                        ? 'Message signé « ${message.senderSignature} »'
                        : 'Message anonyme',
                    style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            Text(
              formatRelativeTime(message.createdAt),
              style: GoogleFonts.inter(fontSize: 12, color: AnonymColors.textSecondaryDark),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AnonymColors.backgroundLight,
                borderRadius: BorderRadius.circular(AnonymRadius.md),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: SelectableText(
                message.content,
                style: GoogleFonts.inter(fontSize: 16, height: 1.45, color: AnonymColors.textPrimaryDark),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  context.go('${AppConstants.share}?messageId=${message.id}');
                },
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Créer une publication avec ce message'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
