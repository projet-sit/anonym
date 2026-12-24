import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:anonym_mobile/core/network/api_client.dart';
import 'package:anonym_mobile/core/providers/app_providers.dart';
import 'package:anonym_mobile/core/theme/anonym_theme.dart';
import 'package:anonym_mobile/core/utils/download_png.dart';
import 'package:anonym_mobile/data/models.dart';

final _shareMessagesProvider = FutureProvider.autoDispose<MessagePage>((ref) async {
  return ref.watch(apiProvider).getMessages(page: 0, size: 50);
});

class _Template {
  final String id;
  final String label;
  final List<Color> background;
  final Color textColor;
  final Color accent;
  final Color cardColor;

  const _Template({
    required this.id,
    required this.label,
    required this.background,
    required this.textColor,
    required this.accent,
    required this.cardColor,
  });
}

const List<_Template> _templates = [
  _Template(
    id: 'minimalist',
    label: 'Minimaliste',
    background: [Colors.white, Color(0xFFF1F5F9)],
    textColor: Color(0xFF0F172A),
    accent: Color(0xFF6B21A8),
    cardColor: Color(0xFFF8FAFC),
  ),
  _Template(
    id: 'elegant',
    label: 'Élégant',
    background: [Color(0xFFFDF4FF), Color(0xFFEDE9FE)],
    textColor: Color(0xFF3B0764),
    accent: Color(0xFF7E22CE),
    cardColor: Color(0xFFFFFFFF),
  ),
  _Template(
    id: 'colorful',
    label: 'Coloré',
    background: [Color(0xFFFFE4E6), Color(0xFFFEF3C7)],
    textColor: Color(0xFF1F2937),
    accent: Color(0xFFDB2777),
    cardColor: Color(0xCCFFFFFF),
  ),
  _Template(
    id: 'dark',
    label: 'Sombre',
    background: [Color(0xFF0F172A), Color(0xFF1E1B4B)],
    textColor: Color(0xFFF8FAFC),
    accent: Color(0xFFA855F7),
    cardColor: Color(0xFF1E293B),
  ),
  _Template(
    id: 'gradient',
    label: 'Dégradé',
    background: [Color(0xFF6B21A8), Color(0xFFA855F7)],
    textColor: Colors.white,
    accent: Color(0xFFFDE68A),
    cardColor: Color(0x26FFFFFF),
  ),
];

enum ShareFormat { square, story }

class SharePage extends ConsumerStatefulWidget {
  final String? initialMessageId;
  const SharePage({super.key, this.initialMessageId});

  @override
  ConsumerState<SharePage> createState() => _SharePageState();
}

class _SharePageState extends ConsumerState<SharePage> {
  final GlobalKey _previewKey = GlobalKey();
  final TextEditingController _responseController = TextEditingController();
  String? _selectedMessageId;
  int _templateIndex = 0;
  ShareFormat _format = ShareFormat.square;
  bool _exporting = false;

  @override
  void dispose() {
    _responseController.dispose();
    super.dispose();
  }

  AnonymMessage? _pickMessage(List<AnonymMessage> messages) {
    if (messages.isEmpty) return null;
    final wanted = _selectedMessageId ?? widget.initialMessageId;
    if (wanted != null) {
      for (final m in messages) {
        if (m.id == wanted) return m;
      }
    }
    return messages.first;
  }

  Future<void> _saveImage(AnonymMessage message) async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      // Laisse Flutter peindre le cadre avant la capture.
      await WidgetsBinding.instance.endOfFrame;
      final boundary = _previewKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) throw StateError('Aperçu indisponible');
      final pixelRatio = 1080 / boundary.size.width;
      final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) throw StateError('Export PNG impossible');
      final Uint8List bytes = byteData.buffer.asUint8List();
      final filename = 'anonym_${_format == ShareFormat.story ? 'story_1080x1920' : 'square_1080x1080'}_${message.id.substring(0, 8)}.png';
      final ok = await downloadPng(bytes, filename);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'Image $filename téléchargée (1080 px).'
                : 'Le téléchargement direct n\'est pas disponible sur cette plateforme.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export impossible : $e'), behavior: SnackBarBehavior.floating),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _copyCaption(AnonymMessage message) async {
    final response = _responseController.text.trim();
    final caption = response.isEmpty
        ? '« ${message.content} »\n\nReçu anonymement sur ANONYM.'
        : '« ${message.content} »\n\n${response}\n\nReçu anonymement sur ANONYM.';
    await Clipboard.setData(ClipboardData(text: caption));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Texte copié dans le presse-papiers.'), behavior: SnackBarBehavior.floating),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(_shareMessagesProvider);
    final template = _templates[_templateIndex];

    return Scaffold(
      backgroundColor: AnonymColors.backgroundLight,
      appBar: AppBar(
        title: Text('Partager', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: () => ref.invalidate(_shareMessagesProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: messagesAsync.when(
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
                    onPressed: () => ref.invalidate(_shareMessagesProvider),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ],
              ),
            ),
          ),
          data: (page) {
            final message = _pickMessage(page.content);
            if (message == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome_outlined, size: 64, color: AnonymColors.primary.withOpacity(0.35)),
                      const SizedBox(height: 16),
                      Text('Aucun message à partager', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(
                        'Recevez d\'abord un message anonyme via votre lien, puis revenez créer une publication.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(fontSize: 13, color: AnonymColors.textSecondaryDark),
                      ),
                    ],
                  ),
                ),
              );
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                final horizontal = constraints.maxWidth >= 900;
                final editor = _buildEditor(message, page.content);
                final preview = _buildPreview(message, template);

                if (horizontal) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(AnonymSpacing.lg),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: editor),
                        const SizedBox(width: AnonymSpacing.xl),
                        Expanded(flex: 5, child: preview),
                      ],
                    ),
                  );
                }
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(AnonymSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [editor, const SizedBox(height: AnonymSpacing.lg), preview],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildEditor(AnonymMessage message, List<AnonymMessage> messages) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Créer une publication', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark)),
        const SizedBox(height: 4),
        Text('Transformez un message anonyme en publication graphique branded ANONYM.', style: GoogleFonts.inter(fontSize: 13, color: AnonymColors.textSecondaryDark)),
        const SizedBox(height: AnonymSpacing.md),
        DropdownButtonFormField<String>(
          value: message.id,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Message source', prefixIcon: Icon(Icons.message_outlined)),
          items: messages
              .map((m) => DropdownMenuItem<String>(
                    value: m.id,
                    child: Text(m.content, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ))
              .toList(),
          onChanged: (value) => setState(() => _selectedMessageId = value),
        ),
        const SizedBox(height: AnonymSpacing.md),
        TextField(
          controller: _responseController,
          maxLength: 220,
          maxLines: 3,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Ma réponse (optionnelle)',
            hintText: 'Ex. Merci beaucoup, ça me touche énormément !',
            prefixIcon: Icon(Icons.reply_outlined),
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: AnonymSpacing.sm),
        Text('Modèle', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark)),
        const SizedBox(height: AnonymSpacing.sm),
        SizedBox(
          height: 104,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _templates.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final t = _templates[index];
              final selected = index == _templateIndex;
              return GestureDetector(
                onTap: () => setState(() => _templateIndex = index),
                child: Container(
                  width: 96,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: t.background, begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(AnonymRadius.lg),
                    border: Border.all(
                      color: selected ? AnonymColors.primary : const Color(0xFFE2E8F0),
                      width: selected ? 3 : 1.5,
                    ),
                    boxShadow: selected ? [AnonymShadows.sm] : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.format_quote_rounded, color: t.accent, size: 28),
                      const SizedBox(height: 6),
                      Text(t.label, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: t.textColor)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AnonymSpacing.md),
        Text('Format', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark)),
        const SizedBox(height: AnonymSpacing.sm),
        SegmentedButton<ShareFormat>(
          segments: const [
            ButtonSegment(value: ShareFormat.square, icon: Icon(Icons.crop_square, size: 18), label: Text('Carré 1080×1080')),
            ButtonSegment(value: ShareFormat.story, icon: Icon(Icons.stay_current_portrait, size: 18), label: Text('Story 1080×1920')),
          ],
          selected: {_format},
          onSelectionChanged: (selection) => setState(() => _format = selection.first),
        ),
        const SizedBox(height: AnonymSpacing.md),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _exporting ? null : () => _saveImage(message),
                icon: _exporting
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
                    : const Icon(Icons.download_rounded),
                label: Text(_format == ShareFormat.story ? 'Télécharger la story (PNG)' : 'Télécharger l\'image (PNG)'),
              ),
            ),
            const SizedBox(width: 10),
            IconButton.outlined(
              tooltip: 'Copier la légende',
              onPressed: () => _copyCaption(message),
              icon: const Icon(Icons.copy_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'L\'image est exportée en 1080 px de large, sans aucune donnée identifiant l\'expéditeur (signature volontaire uniquement).',
          style: GoogleFonts.inter(fontSize: 11.5, color: AnonymColors.textSecondaryDark),
        ),
      ],
    );
  }

  Widget _buildPreview(AnonymMessage message, _Template template) {
    final response = _responseController.text.trim();
    final isStory = _format == ShareFormat.story;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Aperçu', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: AnonymColors.textPrimaryDark)),
        const SizedBox(height: AnonymSpacing.sm),
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isStory ? 330 : 430),
            child: AspectRatio(
              aspectRatio: isStory ? 9 / 16 : 1,
              child: FittedBox(
                fit: BoxFit.contain,
                child: RepaintBoundary(
                  key: _previewKey,
                  child: _SharePreview(
                    template: template,
                    label: template.label,
                    message: message,
                    response: response,
                    isStory: isStory,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Carte de publication rendue à taille fixe (base 1080 px de large) puis
/// mise à l'échelle par FittedBox ; la capture utilise un pixelRatio calculé
/// pour produire exactement une image 1080×1080 ou 1080×1920.
class _SharePreview extends StatelessWidget {
  final _Template template;
  final String label;
  final AnonymMessage message;
  final String response;
  final bool isStory;

  const _SharePreview({
    required this.template,
    required this.label,
    required this.message,
    required this.response,
    required this.isStory,
  });

  @override
  Widget build(BuildContext context) {
    const double width = 1080;
    final double height = isStory ? 1920 : 1080;
    final bool lightText = template.textColor == Colors.white;

    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: template.background,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Cercles décoratifs
            Positioned(
              top: -120,
              right: -100,
              child: Container(
                width: 380,
                height: 380,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: template.accent.withOpacity(lightText ? 0.22 : 0.10),
                ),
              ),
            ),
            Positioned(
              bottom: -140,
              left: -110,
              child: Container(
                width: 420,
                height: 420,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: template.accent.withOpacity(lightText ? 0.18 : 0.08),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 84, vertical: isStory ? 120 : 78),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // En-tête / branding
                  Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: template.accent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          Icons.mark_chat_unread_outlined,
                          color: lightText ? const Color(0xFF3B0764) : Colors.white,
                          size: 36,
                        ),
                      ),
                      const SizedBox(width: 22),
                      Text(
                        'ANONYM',
                        style: GoogleFonts.inter(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 6,
                          color: template.textColor,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                        decoration: BoxDecoration(
                          color: template.cardColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          label,
                          style: GoogleFonts.inter(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: template.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '“',
                          style: GoogleFonts.inter(
                            fontSize: 150,
                            height: 0.7,
                            fontWeight: FontWeight.w800,
                            color: template.accent,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Flexible(
                          child: Text(
                            message.content,
                            maxLines: isStory ? 12 : 5,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: isStory ? 54 : 52,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                              fontStyle: FontStyle.italic,
                              color: template.textColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 26),
                        Text(
                          message.senderSignature != null && message.senderSignature!.isNotEmpty
                              ? '— ${message.senderSignature}'
                              : '— Message anonyme',
                          style: GoogleFonts.inter(
                            fontSize: 30,
                            fontWeight: FontWeight.w500,
                            color: template.textColor.withOpacity(0.75),
                          ),
                        ),
                        if (response.isNotEmpty) ...[
                          SizedBox(height: isStory ? 64 : 40),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(36),
                            decoration: BoxDecoration(
                              color: template.cardColor,
                              borderRadius: BorderRadius.circular(36),
                              border: Border.all(color: template.accent.withOpacity(0.25), width: 2),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MA RÉPONSE',
                                  style: GoogleFonts.inter(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 3,
                                    color: template.accent,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  response,
                                  maxLines: isStory ? 6 : 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 38,
                                    height: 1.3,
                                    fontWeight: FontWeight.w500,
                                    color: template.textColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Pied de page branding
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Reçois tes messages anonymes sur ANONYM',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
                            color: template.textColor.withOpacity(0.72),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.lock_outline_rounded, size: 30, color: template.textColor.withOpacity(0.72)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
