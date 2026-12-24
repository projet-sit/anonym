import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:anonym_mobile/core/theme/anonym_theme.dart';

/// Message bubble dans la boîte de réception
class MessageBubble extends StatelessWidget {
  final String content;
  final String time;
  final bool isRead;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onShare;
  final VoidCallback? onReport;

  const MessageBubble({
    super.key,
    required this.content,
    required this.time,
    this.isRead = false,
    this.onTap,
    this.onDelete,
    this.onShare,
    this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AnonymSpacing.md, vertical: 6),
      child: Card(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AnonymRadius.lg)),
        child: InkWell(
          borderRadius: BorderRadius.circular(AnonymRadius.lg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AnonymSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isRead ? AnonymColors.textSecondaryDark : AnonymColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Text(time, style: GoogleFonts.inter(fontSize: 11, color: AnonymColors.textSecondaryDark)),
                  ],
                ),
                const SizedBox(height: AnonymSpacing.sm),
                Text(
                  content,
                  style: GoogleFonts.inter(fontSize: 15, color: AnonymColors.textPrimaryDark, height: 1.4),
                ),
                const SizedBox(height: AnonymSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (onShare != null) _actionIcon(Icons.share, onShare!),
                    if (onReport != null) _actionIcon(Icons.flag, onReport!, color: AnonymColors.error),
                    if (onDelete != null) _actionIcon(Icons.delete_outline, onDelete!, color: AnonymColors.error),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionIcon(IconData icon, VoidCallback onTap, {Color? color}) {
    return IconButton(
      icon: Icon(icon, size: 20, color: color ?? AnonymColors.textSecondaryDark),
      onPressed: onTap,
      constraints: const BoxConstraints(),
      padding: EdgeInsets.zero,
    );
  }
}
