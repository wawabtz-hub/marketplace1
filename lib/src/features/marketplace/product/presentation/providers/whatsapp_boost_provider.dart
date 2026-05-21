import 'package:flutter_riverpod/flutter_riverpod.dart';


/// WhatsApp boost state — trackable sharing analytics
class WhatsAppBoostState {
  final Map<String, ProductShareAnalytics> productAnalytics;
  final bool isGenerating;

  const WhatsAppBoostState({
    this.productAnalytics = const {},
    this.isGenerating = false,
  });

  WhatsAppBoostState copyWith({
    Map<String, ProductShareAnalytics>? productAnalytics,
    bool? isGenerating,
  }) {
    return WhatsAppBoostState(
      productAnalytics: productAnalytics ?? this.productAnalytics,
      isGenerating: isGenerating ?? this.isGenerating,
    );
  }

  ProductShareAnalytics? forProduct(String productId) =>
      productAnalytics[productId];
}

/// Per-product share tracking
class ProductShareAnalytics {
  final String productId;
  final DateTime firstSharedAt;
  final int totalShares;
  final int linkClicks;
  final int chatsStarted;
  final int ordersRequested;
  final List<ShareEvent> recentEvents;

  const ProductShareAnalytics({
    required this.productId,
    required this.firstSharedAt,
    this.totalShares = 0,
    this.linkClicks = 0,
    this.chatsStarted = 0,
    this.ordersRequested = 0,
    this.recentEvents = const [],
  });

  ProductShareAnalytics copyWith({
    int? totalShares,
    int? linkClicks,
    int? chatsStarted,
    int? ordersRequested,
    List<ShareEvent>? recentEvents,
  }) {
    return ProductShareAnalytics(
      productId: productId,
      firstSharedAt: firstSharedAt,
      totalShares: totalShares ?? this.totalShares,
      linkClicks: linkClicks ?? this.linkClicks,
      chatsStarted: chatsStarted ?? this.chatsStarted,
      ordersRequested: ordersRequested ?? this.ordersRequested,
      recentEvents: recentEvents ?? this.recentEvents,
    );
  }

  String get summary {
    final parts = <String>[];
    if (linkClicks > 0) parts.add('$linkClicks people clicked');
    if (chatsStarted > 0) parts.add('$chatsStarted chats started');
    if (ordersRequested > 0) parts.add('$ordersRequested order request${ordersRequested > 1 ? 's' : ''} received');
    return parts.isNotEmpty ? parts.join('\n') : 'No clicks yet';
  }

  int get totalEngagement => linkClicks + chatsStarted + ordersRequested;
}

/// Share event record
class ShareEvent {
  final String platform; // whatsapp_status, whatsapp_group, whatsapp_dm
  final DateTime sharedAt;
  final int? clicksFrom; // clicks attributed to this share
  final int? chatsFrom;
  final int? ordersFrom;

  const ShareEvent({
    required this.platform,
    required this.sharedAt,
    this.clicksFrom,
    this.chatsFrom,
    this.ordersFrom,
  });
}

/// WhatsApp share card data
class WhatsAppShareCard {
  final String productId;
  final String productName;
  final String price;
  final String location;
  final String? imageUrl;
  final String sellerName;
  final int trustScore;
  final bool isUrgent;
  final String? urgentReason;
  final String productLink;
  final String watermark;

  const WhatsAppShareCard({
    required this.productId,
    required this.productName,
    required this.price,
    required this.location,
    this.imageUrl,
    required this.sellerName,
    required this.trustScore,
    this.isUrgent = false,
    this.urgentReason,
    required this.productLink,
    this.watermark = 'WeAfrica',
  });

  String get caption {
    final buffer = StringBuffer();
    buffer.writeln('📱 $productName');
    buffer.writeln('💰 $price');
    if (isUrgent) {
      const labels = {
        'need_money_today': '⚡ Need money today',
        'moving_out': '⚡ Moving out',
        'must_sell_this_week': '⚡ Must sell this week',
      };
      buffer.writeln(labels[urgentReason] ?? '⚡ Urgent');
    }
    buffer.writeln('⭐ Trust Score $trustScore/100');
    buffer.writeln('📍 $location');
    buffer.writeln();
    buffer.writeln('View on $watermark:');
    buffer.writeln(productLink);
    return buffer.toString();
  }
}


class WhatsAppBoostNotifier extends StateNotifier<WhatsAppBoostState> {
  WhatsAppBoostNotifier() : super(const WhatsAppBoostState());

  /// Record a share event
  void recordShare({
    required String productId,
    String platform = 'whatsapp_status',
  }) {
    final existing = state.productAnalytics[productId];
    final now = DateTime.now();

    final updated = (existing ?? ProductShareAnalytics(
      productId: productId,
      firstSharedAt: now,
    )).copyWith(
      totalShares: (existing?.totalShares ?? 0) + 1,
      recentEvents: [
        ShareEvent(platform: platform, sharedAt: now),
        ...?existing?.recentEvents.take(9),
      ],
    );

    state = state.copyWith(
      productAnalytics: {...state.productAnalytics, productId: updated},
    );
  }

  /// Record a link click from a share
  void recordClick(String productId) {
    final existing = state.productAnalytics[productId];
    if (existing == null) return;

    final updated = existing.copyWith(
      linkClicks: existing.linkClicks + 1,
    );
    state = state.copyWith(
      productAnalytics: {...state.productAnalytics, productId: updated},
    );
  }

  /// Record a chat started after clicking shared link
  void recordChatStarted(String productId) {
    final existing = state.productAnalytics[productId];
    if (existing == null) return;

    final updated = existing.copyWith(
      chatsStarted: existing.chatsStarted + 1,
    );
    state = state.copyWith(
      productAnalytics: {...state.productAnalytics, productId: updated},
    );
  }

  /// Record an order request from shared link
  void recordOrderRequested(String productId) {
    final existing = state.productAnalytics[productId];
    if (existing == null) return;

    final updated = existing.copyWith(
      ordersRequested: existing.ordersRequested + 1,
    );
    state = state.copyWith(
      productAnalytics: {...state.productAnalytics, productId: updated},
    );
  }

  /// Build a share card for a product
  WhatsAppShareCard buildShareCard({
    required String productId,
    required String productName,
    required double price,
    required String currency,
    required String location,
    String? imageUrl,
    required String sellerName,
    required int trustScore,
    bool isUrgent = false,
    String? urgentReason,
  }) {
    final link = 'https://weafrica.app/product/$productId';

    return WhatsAppShareCard(
      productId: productId,
      productName: productName,
      price: '$currency ${price.toStringAsFixed(0)}',
      location: location,
      imageUrl: imageUrl,
      sellerName: sellerName,
      trustScore: trustScore,
      isUrgent: isUrgent,
      urgentReason: urgentReason,
      productLink: link,
      watermark: 'WeAfrica',
    );
  }

  /// Load mock analytics for demo
  void loadMockAnalytics() {
    final now = DateTime.now();
    state = state.copyWith(
      productAnalytics: {
        'urgent_1': ProductShareAnalytics(
          productId: 'urgent_1',
          firstSharedAt: now.subtract(const Duration(hours: 6)),
          totalShares: 5,
          linkClicks: 12,
          chatsStarted: 3,
          ordersRequested: 1,
        ),
        'avail_1': ProductShareAnalytics(
          productId: 'avail_1',
          firstSharedAt: now.subtract(const Duration(hours: 2)),
          totalShares: 2,
          linkClicks: 5,
          chatsStarted: 1,
          ordersRequested: 0,
        ),
      },
    );
  }
}

final whatsappBoostProvider =
    StateNotifierProvider<WhatsAppBoostNotifier, WhatsAppBoostState>(
  (ref) => WhatsAppBoostNotifier(),
);