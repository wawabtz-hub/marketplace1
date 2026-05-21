import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weafrica_marketplace/src/features/marketplace/product/presentation/providers/whatsapp_boost_provider.dart';

/// WhatsApp share bottom sheet — auto-generated share card with tracking
class WhatsAppShareSheet extends ConsumerStatefulWidget {
  final WhatsAppShareCard shareCard;

  const WhatsAppShareSheet({super.key, required this.shareCard});

  @override
  ConsumerState<WhatsAppShareSheet> createState() => _WhatsAppShareSheetState();

  /// Show the sheet as a modal
  static Future<void> show(BuildContext context, WhatsAppShareCard card) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => WhatsAppShareSheet(shareCard: card),
    );
  }
}

class _WhatsAppShareSheetState extends ConsumerState<WhatsAppShareSheet> {
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    final card = widget.shareCard;
    final theme = Theme.of(context);
    final analytics = ref.watch(whatsappBoostProvider).forProduct(card.productId);
    final notifier = ref.read(whatsappBoostProvider.notifier);

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Text('Share to WhatsApp', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('Your listing will be shared with a generated caption',
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
              const SizedBox(height: 24),

              // Preview card (what the buyer sees)
              _buildPreviewCard(theme, card),
              const SizedBox(height: 24),

              // Generated caption preview
              _buildCaptionPreview(theme, card),
              const SizedBox(height: 24),

              // Analytics (if shared before)
              if (analytics != null) _buildAnalytics(theme, analytics),
              if (analytics != null) const SizedBox(height: 24),

              // Share buttons
              _buildShareButtons(theme, card, notifier),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  /// Preview of what the share card looks like
  Widget _buildPreviewCard(ThemeData theme, WhatsAppShareCard card) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF075E54).withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF075E54).withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.chat, color: const Color(0xFF25D366), size: 20),
              const SizedBox(width: 8),
              Text('WhatsApp Preview',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: const Color(0xFF075E54),
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
          const SizedBox(height: 12),
          // Product image preview
          if (card.imageUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 180,
                width: double.infinity,
                color: Colors.grey.shade200,
                child: Image.network(card.imageUrl!, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const Center(child: Icon(Icons.image, size: 48, color: Colors.grey))),
              ),
            ),
          const SizedBox(height: 12),
          Text(card.productName,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(card.price,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              )),
          if (card.isUrgent) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text('⚡ URGENT',
                  style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.star, size: 14, color: Colors.amber.shade700),
              const SizedBox(width: 4),
              Text('Trust Score ${card.trustScore}/100',
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey.shade700)),
              const Spacer(),
              Icon(Icons.location_on, size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Text(card.location,
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text('WeAfrica',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onPrimaryContainer,
                )),
          ),
        ],
      ),
    );
  }

  /// Generated caption that will be shared
  Widget _buildCaptionPreview(ThemeData theme, WhatsAppShareCard card) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.text_fields, size: 14, color: Colors.grey.shade600),
              const SizedBox(width: 6),
              Text('Generated caption',
                  style: theme.textTheme.labelSmall?.copyWith(color: Colors.grey.shade600)),
            ],
          ),
          const SizedBox(height: 8),
          Text(card.caption,
              style: theme.textTheme.bodySmall?.copyWith(height: 1.5)),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  /// Share analytics — trackable results
  Widget _buildAnalytics(ThemeData theme, ProductShareAnalytics analytics) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics, size: 16, color: Colors.green.shade700),
              const SizedBox(width: 6),
              Text('Share performance',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _analyticsMetric('👁️', '${analytics.linkClicks}', 'clicked'),
              Container(width: 1, height: 30, color: Colors.grey.shade200),
              _analyticsMetric('💬', '${analytics.chatsStarted}', 'chats'),
              Container(width: 1, height: 30, color: Colors.grey.shade200),
              _analyticsMetric('📦', '${analytics.ordersRequested}', 'orders'),
            ],
          ),
          if (analytics.summary.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(analytics.summary,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.green.shade800,
                  fontWeight: FontWeight.w500,
                )),
          ],
        ],
      ),
    );
  }

  Widget _analyticsMetric(String icon, String value, String label) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  /// Share action buttons
  Widget _buildShareButtons(
    ThemeData theme,
    WhatsAppShareCard card,
    WhatsAppBoostNotifier notifier,
  ) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              notifier.recordShare(productId: card.productId, platform: 'whatsapp_status');
              Navigator.pop(context);
              // TODO: Open WhatsApp with share intent
            },
            icon: Icon(Icons.camera, color: Colors.white, size: 20),
            label: const Text('Share to WhatsApp Status'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF25D366),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              notifier.recordShare(productId: card.productId, platform: 'whatsapp_group');
              Navigator.pop(context);
              // TODO: Open WhatsApp group share
            },
            icon: const Icon(Icons.group, size: 20),
            label: const Text('Share to WhatsApp Group'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              side: const BorderSide(color: Color(0xFF25D366)),
              foregroundColor: const Color(0xFF25D366),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              notifier.recordShare(productId: card.productId, platform: 'whatsapp_dm');
              Navigator.pop(context);
              // TODO: Copy link to clipboard
            },
            icon: const Icon(Icons.link, size: 20),
            label: const Text('Copy Link'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      ],
    );
  }
}