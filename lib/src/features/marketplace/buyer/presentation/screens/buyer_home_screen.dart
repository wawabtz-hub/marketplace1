import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:weafrica_marketplace/src/core/constants/app_constants.dart';
import 'package:weafrica_marketplace/src/core/utils/currency_formatter.dart';
import 'package:weafrica_marketplace/src/features/marketplace/auth/presentation/providers/auth_provider.dart';
import 'package:weafrica_marketplace/src/features/marketplace/product/presentation/providers/nearby_feed_provider.dart';
import 'package:weafrica_marketplace/src/shared_widgets/trust_score_badge.dart';
import 'package:weafrica_marketplace/src/shared_widgets/shimmer_loader.dart';
import 'package:weafrica_marketplace/src/theme.dart';

/// Redesigned Buyer Home Screen
/// Sections (priority order): URGENT → AVAILABLE NOW → NEARBY FEED → JUST SOLD → TRENDING
class BuyerHomeScreen extends ConsumerStatefulWidget {
  const BuyerHomeScreen({super.key});

  @override
  ConsumerState<BuyerHomeScreen> createState() => _BuyerHomeScreenState();
}

class _BuyerHomeScreenState extends ConsumerState<BuyerHomeScreen> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider);
      final currency = ref.read(userCurrencyProvider);
      ref
          .read(nearbyFeedNotifierProvider.notifier)
          .loadRealData(ref, user?.countryCode ?? 'MW');
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final feedState = ref.watch(nearbyFeedNotifierProvider);
    final user = ref.watch(currentUserProvider);
    final currency = ref.watch(userCurrencyProvider);
    final area = ref.watch(selectedAreaProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            final user = ref.read(currentUserProvider);
            final currency = ref.read(userCurrencyProvider);
            ref
                .read(nearbyFeedNotifierProvider.notifier)
                .loadRealData(ref, user?.countryCode ?? 'MW');
          },
          color: WeAfricaTheme.primaryGreen,
          child: CustomScrollView(
            controller: _scrollCtrl,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // ─── Header ───
              SliverToBoxAdapter(
                child: _buildHeader(theme, user, feedState, currency, area),
              ),

              // ─── Search + Quick Sell ───
              SliverToBoxAdapter(child: _buildSearchAndQuickSell(theme)),

              // ─── Top ecosystem categories ───
              SliverToBoxAdapter(child: _buildTopCategories(theme)),

              // ─── Filter chips ───
              SliverToBoxAdapter(child: _buildFilterChips(theme, feedState)),

              // ─── Loading shimmer ───
              if (feedState.isLoading)
                const SliverToBoxAdapter(child: ShimmerFeedSection(count: 4)),

              // ─── SECTION 1: URGENT ───
              if (!feedState.isLoading && feedState.urgentProducts.isNotEmpty)
                SliverToBoxAdapter(
                  child: _buildSectionHeader(
                    theme,
                    '⚡ URGENT',
                    'Next 24 hours',
                    Colors.red,
                  ),
                ),
              if (feedState.urgentProducts.isNotEmpty)
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 200,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: feedState.urgentProducts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) => _buildUrgentCard(
                        theme,
                        feedState.urgentProducts[i],
                        currency,
                      ),
                    ),
                  ),
                ),

              // ─── SECTION 2: AVAILABLE NOW ───
              if (!feedState.isLoading &&
                  feedState.availableNowProducts.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _buildSectionHeader(
                    theme,
                    '🟢 AVAILABLE NOW',
                    null,
                    Colors.green,
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 180,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: feedState.availableNowProducts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) => _buildAvailableNowCard(
                        theme,
                        feedState.availableNowProducts[i],
                        currency,
                      ),
                    ),
                  ),
                ),
              ],

              // ─── SECTION 3: NEARBY FEED ───
              if (!feedState.isLoading) ...[
                SliverToBoxAdapter(
                  child: _buildSectionHeader(
                    theme,
                    '📍 NEARBY FEED',
                    '${feedState.filteredNearby.length} items',
                    null,
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, i) {
                    final product = feedState.filteredNearby[i];
                    return _buildNearbyCard(theme, product, currency);
                  }, childCount: feedState.filteredNearby.length),
                ),
              ],

              // ─── SECTION 4: JUST SOLD ───
              if (!feedState.isLoading &&
                  feedState.justSoldProducts.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _buildSectionHeader(
                    theme,
                    '✓ JUST SOLD',
                    'Recently',
                    Colors.grey,
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 120,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: feedState.justSoldProducts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) => _buildJustSoldCard(
                        theme,
                        feedState.justSoldProducts[i],
                        currency,
                      ),
                    ),
                  ),
                ),
              ],

              // ─── SECTION 5: TRENDING ───
              if (!feedState.isLoading &&
                  feedState.trendingProducts.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _buildSectionHeader(
                    theme,
                    '🔥 TRENDING',
                    'Heat map',
                    Colors.deepOrange,
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 160,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: feedState.trendingProducts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) => _buildTrendingCard(
                        theme,
                        feedState.trendingProducts[i],
                      ),
                    ),
                  ),
                ),
              ],

              // Bottom padding
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPostOptions(context),
        icon: const Icon(Icons.add),
        label: const Text('Post'),
        backgroundColor: WeAfricaTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,

      // ─── Bottom Navigation ───
      bottomNavigationBar: _buildBottomNav(theme, feedState),
    );
  }

  // ─── Header ───
  Widget _buildHeader(
    ThemeData theme,
    user,
    NearbyFeedState feedState,
    String currency,
    String area,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                // Area picker
              },
              child: Row(
                children: [
                  const Icon(Icons.location_on, size: 20, color: Colors.green),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      'Lilongwe, $area',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down, size: 18),
                ],
              ),
            ),
          ),
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text('🟢 Online', style: theme.textTheme.bodySmall),
          const Spacer(),
          // Balance
          GestureDetector(
            onTap: () => context.push('/profile'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                CurrencyFormatter.format(feedState.sellerBalance, currency),
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Notifications
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, size: 22),
                onPressed: () => context.push('/notifications'),
              ),
              if (feedState.unreadNotifications > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${feedState.unreadNotifications}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          // Chat
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline, size: 22),
            onPressed: () => context.push('/chats'),
          ),
        ],
      ),
    );
  }

  // ─── Search + Quick Sell (combined section) ───
  Widget _buildSearchAndQuickSell(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(WeAfricaTheme.radiusMd),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: 'Search WeAfrica',
                      prefixIcon: Icon(
                        Icons.search,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                      ),
                      filled: true,
                      fillColor: Colors.transparent,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(WeAfricaTheme.radiusMd),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 70,
                height: 52,
                child: InkWell(
                  onTap: () => _showAllCategories(context),
                  borderRadius: BorderRadius.circular(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.grid_view_rounded,
                        color: WeAfricaTheme.primaryGreen,
                        size: 28,
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Menu',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: () => context.push('/seller/quick-sell'),
              icon: const Icon(Icons.bolt, size: 24),
              label: const Text(
                'QUICK SELL — 10 seconds',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.2,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: WeAfricaTheme.primaryGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(WeAfricaTheme.radiusMd),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Filter Chips ───
  Widget _buildFilterChips(ThemeData theme, NearbyFeedState state) {
    final filters = [
      _FilterChipData('availableNow', '🟢 Available now'),
      _FilterChipData('sellerOnline', '💬 Online'),
      _FilterChipData('urgentSale', '⚡ Urgent'),
      _FilterChipData('lowestPrice', '💰 Lowest'),
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final f = filters[i];
          final isActive = _isFilterActive(state.filters, f.id);
          return GestureDetector(
            onTap: () => ref
                .read(nearbyFeedNotifierProvider.notifier)
                .toggleFilter(f.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isActive
                    ? WeAfricaTheme.primaryGreen.withOpacity(0.1)
                    : theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(WeAfricaTheme.radiusXl),
                border: Border.all(
                  color: isActive
                      ? WeAfricaTheme.primaryGreen
                      : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Text(
                f.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isActive
                      ? WeAfricaTheme.primaryGreen
                      : theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  bool _isFilterActive(NearbyFeedFilters f, String id) {
    switch (id) {
      case 'availableNow':
        return f.availableNow;
      case 'sellerOnline':
        return f.sellerOnline;
      case 'deliveryToday':
        return f.deliveryToday;
      case 'urgentSale':
        return f.urgentSale;
      case 'lowestPrice':
        return f.lowestPrice;
      default:
        return false;
    }
  }

  // ─── Section Header ───
  Widget _buildSectionHeader(
    ThemeData theme,
    String title,
    String? subtitle,
    Color? accent,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        children: [
          if (accent != null) ...[
            Container(
              width: 4,
              height: 20,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(width: 8),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const Spacer(),
          TextButton(onPressed: () {}, child: const Text('See all')),
        ],
      ),
    );
  }

  // ─── Urgent Card ───
  Widget _buildUrgentCard(ThemeData theme, product, String currency) {
    return GestureDetector(
      onTap: () => context.push('/product/${product.id}'),
      child: Container(
        width: 260,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(WeAfricaTheme.radiusLg),
          border: Border.all(color: Colors.red.withOpacity(0.15)),
          boxShadow: WeAfricaTheme.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(15),
                  ),
                  child: Image.network(
                    product.imageUrls.first,
                    height: 110,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(height: 110, color: Colors.grey.shade200),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      '⚡ URGENT',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: TrustScoreBadge(
                    score: product.sellerTrustScore,
                    sellerIsVerified: product.sellerIsVerified,
                    sellerVerificationLevel: product.sellerVerificationLevel,
                    sellerPremiumTrusted: product.sellerPremiumTrusted,
                    compact: true,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${CurrencyFormatter.format(product.price, currency)}  ${product.urgencyLabel}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 12,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        product.location ?? '',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                      const Spacer(),
                      if (product.sellerOnline) ...[
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Online',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.green,
                            fontSize: 11,
                          ),
                        ),
                      ],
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

  // ─── Available Now Card ───
  Widget _buildAvailableNowCard(ThemeData theme, product, String currency) {
    return GestureDetector(
      onTap: () => context.push('/product/${product.id}'),
      child: Container(
        width: 220,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(WeAfricaTheme.radiusMd),
          boxShadow: WeAfricaTheme.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(13),
                  ),
                  child: Image.network(
                    product.imageUrls.first,
                    height: 100,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(height: 100, color: Colors.grey.shade200),
                  ),
                ),
                if (product.sellerOnline)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('🟢', style: TextStyle(fontSize: 10)),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    CurrencyFormatter.format(product.price, currency),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      TrustScoreBadge(
                        score: product.sellerTrustScore,
                    sellerIsVerified: product.sellerIsVerified,
                    sellerVerificationLevel: product.sellerVerificationLevel,
                    sellerPremiumTrusted: product.sellerPremiumTrusted,
                        compact: true,
                        showLabel: false,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        product.location?.split(',').first ?? '',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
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

  // ─── Nearby Feed Card ───
  Widget _buildNearbyCard(ThemeData theme, product, String currency) {
    final isLowest = product.isLowestPriceInArea;

    return GestureDetector(
      onTap: () => context.push('/product/${product.id}'),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(WeAfricaTheme.radiusMd),
          boxShadow: WeAfricaTheme.cardShadow,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(13),
              ),
              child: Image.network(
                product.imageUrls.first,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 100,
                  height: 100,
                  color: Colors.grey.shade200,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (product.isUrgent)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              '⚡',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          CurrencyFormatter.format(product.price, currency),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        if (isLowest) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '🏷️ Lowest in ${product.area ?? ''}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 12, color: Colors.grey),
                        const SizedBox(width: 2),
                        Text(
                          '${product.location ?? ''} · ${product.areaSimilarCount} similar',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                        ),
                        const Spacer(),
                        if (product.sellerOnline) ...[
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            'Online',
                            style: TextStyle(
                              color: Colors.green,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        if (!product.sellerOnline) ...[
                          Text(
                            '${product.viewCount} views',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Just Sold Card ───
  Widget _buildJustSoldCard(ThemeData theme, product, String currency) {
    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(11),
            ),
            child: Image.network(
              product.imageUrls.first,
              width: 70,
              height: 120,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 70,
                height: 120,
                color: Colors.grey.shade300,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 18),
                  const SizedBox(height: 6),
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${product.area ?? ''} · ${_timeAgo(product.updatedAt)}',
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Trending Card ───
  Widget _buildTrendingCard(ThemeData theme, product) {
    return Container(
      width: 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.deepOrange.withOpacity(0.08),
            Colors.orange.withOpacity(0.04),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.deepOrange.withOpacity(0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('🔥', style: TextStyle(fontSize: 24)),
            const SizedBox(height: 8),
            Text(
              product.name,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              product.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.trending_up, size: 14, color: Colors.deepOrange),
                const SizedBox(width: 4),
                Text(
                  'demand +${product.viewCount}%',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.deepOrange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Bottom Nav ───
  Widget _buildBottomNav(ThemeData theme, NearbyFeedState state) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(Icons.home, 'Home', true),
              _navItem(
                Icons.explore,
                'Explore',
                false,
                onTap: () => context.go('/'),
              ),
              _navItem(
                Icons.add_circle,
                'Sell',
                false,
                isLarge: true,
                onTap: () => context.push('/seller/quick-sell'),
              ),
              _navItemWithBadge(
                Icons.shopping_cart,
                'Cart',
                state.cartCount,
                false,
                onTap: () => context.push('/cart'),
              ),
              _navItem(
                Icons.person,
                'Profile',
                false,
                onTap: () => context.push('/profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    String label,
    bool isActive, {
    bool isLarge = false,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final color = isActive ? theme.colorScheme.primary : Colors.grey;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: isLarge ? 32 : 24),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItemWithBadge(
    IconData icon,
    String label,
    int count,
    bool isActive, {
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final color = isActive ? theme.colorScheme.primary : Colors.grey;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              Icon(icon, color: color, size: 24),
              if (count > 0)
                Positioned(
                  right: -6,
                  top: -4,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes} mins ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  Widget _buildTopCategories(ThemeData theme) {
    final categories = [
      _CategoryData('Vehicles', Icons.directions_car, '/vehicles'),
      _CategoryData('Property', Icons.home_work, '/property'),
      _CategoryData('Jobs', Icons.work, '/jobs'),
      _CategoryData('Services', Icons.handyman, '/services'),
      _CategoryData('Electronics', Icons.devices, '/electronics'),
      _CategoryData('Fashion', Icons.checkroom, '/fashion'),
      _CategoryData('B2B', Icons.business_center, '/b2b'),
      _CategoryData('Agriculture', Icons.agriculture, '/agriculture'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text('Explore WeAfrica', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const Spacer(),
            TextButton(onPressed: () => _showAllCategories(context), child: const Text('View all')),
          ]),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 0.88,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, i) {
              final c = categories[i];
              return InkWell(
                onTap: () => context.push(c.route),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: WeAfricaTheme.primaryGreen.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: WeAfricaTheme.primaryGreen.withValues(alpha: 0.12)),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(c.icon, color: WeAfricaTheme.primaryGreen, size: 26),
                    const SizedBox(height: 8),
                    Text(c.label, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                  ]),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showAllCategories(BuildContext context) {
    final all = [
      _CategoryData('Vehicles & Automotive', Icons.directions_car, '/vehicles'),
      _CategoryData('Property', Icons.home_work, '/property'),
      _CategoryData('Jobs', Icons.work, '/jobs'),
      _CategoryData('Job Seekers', Icons.badge, '/jobs'),
      _CategoryData('Services', Icons.handyman, '/services'),
      _CategoryData('Business to Business', Icons.business_center, '/b2b'),
      _CategoryData('Electronics', Icons.devices, '/electronics'),
      _CategoryData('Phones & Tablets', Icons.phone_android, '/phones-tablets'),
      _CategoryData('Fashion', Icons.checkroom, '/fashion'),
      _CategoryData('Baby & Kids', Icons.child_friendly, '/baby-kids'),
      _CategoryData('Home & Garden', Icons.chair, '/home-garden'),
      _CategoryData('Health & Beauty', Icons.spa, '/health-beauty'),
      _CategoryData('Agriculture', Icons.agriculture, '/agriculture'),
      _CategoryData('Construction', Icons.construction, '/construction'),
      _CategoryData('Events', Icons.event, '/events'),
      _CategoryData('Pets', Icons.pets, '/pets'),
      _CategoryData('Drivers & Delivery', Icons.local_shipping, '/drivers-delivery'),
      _CategoryData('Education & Training', Icons.school, '/education-training'),
      _CategoryData('Tourism & Travel', Icons.travel_explore, '/tourism-travel'),
      _CategoryData('Wholesale Marketplace', Icons.inventory_2, '/wholesale-marketplace'),
      _CategoryData('Local Manufacturers', Icons.factory, '/local-manufacturers'),
      _CategoryData('Creators & Influencers', Icons.video_camera_front, '/creators-influencers'),
      _CategoryData('Freelancers', Icons.laptop_mac, '/freelancers'),
      _CategoryData('Mining & Industrial', Icons.precision_manufacturing, '/mining-industrial'),
      _CategoryData('NGOs & Community', Icons.diversity_3, '/ngos-community'),
      _CategoryData('Repairs & Technicians', Icons.build, '/repairs-technicians'),
      _CategoryData('Financial Services', Icons.account_balance, '/financial-services'),
    ];

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.82,
        minChildSize: 0.45,
        maxChildSize: 0.95,
        builder: (context, controller) => ListView.separated(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: all.length + 1,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            if (i == 0) {
              return const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text('All Categories', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              );
            }
            final c = all[i - 1];
            return ListTile(
              leading: Icon(c.icon, color: WeAfricaTheme.primaryGreen),
              title: Text(c.label),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                context.push(c.route);
              },
            );
          },
        ),
      ),
    );
  }

  void _showPostOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Post on WeAfrica', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ListTile(leading: const Icon(Icons.shopping_bag), title: const Text('Sell Product'), onTap: () => context.push('/seller/add-product')),
            ListTile(leading: const Icon(Icons.bolt), title: const Text('Quick Sell'), onTap: () => context.push('/seller/quick-sell')),
            ListTile(leading: const Icon(Icons.work), title: const Text('Post Job'), onTap: () => context.push('/employer/post-job')),
            ListTile(leading: const Icon(Icons.business_center), title: const Text('Employer Dashboard'), onTap: () => context.push('/employer')),
          ],
        ),
      ),
    );
  }

}


class _CategoryData {
  final String label;
  final IconData icon;
  final String route;
  const _CategoryData(this.label, this.icon, this.route);
}

class _FilterChipData {
  final String id;
  final String label;
  const _FilterChipData(this.id, this.label);
}
