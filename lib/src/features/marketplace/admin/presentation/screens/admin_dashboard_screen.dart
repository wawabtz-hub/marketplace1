import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weafrica_marketplace/src/shared_widgets/loading_button.dart';
import '../../domain/entities/admin_stats.dart';
import '../providers/admin_auth_provider.dart';
import '../providers/admin_provider.dart';
import 'admin_verifications_screen.dart';
import 'admin_sellers_screen.dart';
import 'admin_payments_screen.dart';
import 'admin_payouts_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_subscriptions_screen.dart';
import 'admin_users_screen.dart';
import 'admin_wallets_screen.dart';
import 'admin_fraud_reports_screen.dart';
import 'admin_moderation_screen.dart';
import 'admin_drivers_screen.dart';
import 'admin_analytics_screen.dart';
import 'admin_social_commerce_screen.dart';
import 'admin_seller_growth_screen.dart';
import 'admin_rewards_screen.dart';
import 'admin_vehicles_screen.dart';
import 'admin_jobs_ecosystem_screen.dart';
import 'admin_services_screen.dart';

class _AdminMenuItem {
  final String label;
  final IconData icon;
  const _AdminMenuItem(this.label, this.icon);
}

class _AdminMenuGroup {
  final String title;
  final List<_AdminMenuItem> items;
  const _AdminMenuGroup(this.title, this.items);
}

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  int _selectedIndex = 0;

  static final _menuGroups = [
    _AdminMenuGroup('', [_AdminMenuItem('Dashboard', Icons.dashboard)]),
    _AdminMenuGroup('MARKETPLACE', [
      _AdminMenuItem('Products', Icons.inventory),
      _AdminMenuItem('Vehicles', Icons.directions_car),
    ]),
    _AdminMenuGroup('EMPLOYMENT', [
      _AdminMenuItem('Jobs Ecosystem', Icons.work),
    ]),
    _AdminMenuGroup('GROWTH', [
      _AdminMenuItem('Ads', Icons.campaign),
      _AdminMenuItem('Promotions', Icons.trending_up),
      _AdminMenuItem('Coupons', Icons.discount),
    ]),
    _AdminMenuGroup('OPERATIONS', [
      _AdminMenuItem('Orders', Icons.receipt),
      _AdminMenuItem('Payments', Icons.payments),
      _AdminMenuItem('Payouts', Icons.account_balance_wallet),
      _AdminMenuItem('Revenue', Icons.attach_money),
      _AdminMenuItem('Subscriptions', Icons.card_membership),
    ]),
    _AdminMenuGroup('PAYMENT SECURITY', [
      _AdminMenuItem('Security', Icons.security),
      _AdminMenuItem('Audit Log', Icons.history),
    ]),
    _AdminMenuGroup('TRUST & SAFETY', [
      _AdminMenuItem('Users', Icons.people),
      _AdminMenuItem('Sellers', Icons.store),
      _AdminMenuItem('Moderation', Icons.shield),
      _AdminMenuItem('Verifications', Icons.verified_user),
      _AdminMenuItem('Fraud Reports', Icons.report),
      _AdminMenuItem('Wallets', Icons.wallet),
    ]),
    _AdminMenuGroup('LOGISTICS', [_AdminMenuItem('Drivers', Icons.local_shipping)]),
    _AdminMenuGroup('INSIGHTS', [_AdminMenuItem('Analytics', Icons.analytics)]),
    _AdminMenuGroup('SERVICES', [_AdminMenuItem('Services Ecosystem', Icons.engineering)]),
    _AdminMenuGroup('ENGAGEMENT', [_AdminMenuItem('Social Commerce', Icons.videocam), _AdminMenuItem('Seller Growth', Icons.trending_up), _AdminMenuItem('Rewards', Icons.card_giftcard)]),
  ];

  static final _allItems = _menuGroups.expand((g) => g.items).toList();

  void _navigateTo(String label) {
    final i = _allItems.indexWhere((it) => it.label == label);
    if (i != -1) setState(() => _selectedIndex = i);
  }

  void _refreshAll() {
    final providers = [
      adminStatsProvider,
      adminUsersProvider(null),
      adminSellersProvider,
      adminProductsProvider(null),
      adminOrdersProvider(null),
      adminPaymentsProvider,
      adminDisputesProvider(null),
      adminAdsProvider(null),
      adminPromotionsProvider(null),
      adminCountriesProvider,
      adminAnalyticsProvider(null),
      adminModQueueProvider(null),
      adminDriversProvider(null),
      adminDeliveriesProvider(null),
      adminSubPlansProvider,
      adminSubscriptionsProvider(null),
      adminCouponsProvider(null),
      adminCouponRedemptionsProvider,
      adminRevenueProvider(null),
      adminPayoutsProvider(null),
      adminWithdrawalsProvider(null),
      adminCommissionsProvider,
      adminVehiclesProvider(null),
      adminVehicleInspectionsProvider(null),
      adminJobsProvider(null),
      adminJobApplicationsProvider(null),
      adminJobSeekersProvider(null),
      adminEmployersProvider(null),
      adminPaymentOverviewProvider,
      adminPaymentSecurityProvider(null),
      adminPaymentAuditLogProvider(null),
      adminIdentityVerificationsProvider,
      adminFraudReportsProvider,
      adminSellerWalletsProvider,
    ];
    for (final p in providers) {
      ref.invalidate(p);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.admin_panel_settings, size: 28, color: theme.colorScheme.onPrimary),
            const SizedBox(width: 8),
            const Text('WeAfrica Admin'),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), tooltip: 'Refresh All', onPressed: _refreshAll),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(adminAuthenticatedProvider.notifier).state = false,
          ),
        ],
      ),
      body: Row(children: [
        Container(
          width: 240,
          color: theme.colorScheme.surfaceContainerLow,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: theme.colorScheme.primary,
                  child: Icon(Icons.admin_panel_settings, color: theme.colorScheme.onPrimary, size: 18),
                ),
                const SizedBox(width: 8),
                Text('Admin Portal', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
              ]),
            ),
            const Divider(height: 1),
            Expanded(child: ListView(padding: const EdgeInsets.symmetric(vertical: 8), children: _buildMenu(theme))),
          ]),
        ),
        const VerticalDivider(width: 1),
        Expanded(child: _buildContent(theme)),
      ]),
    );
  }

  List<Widget> _buildMenu(ThemeData theme) {
    final w = <Widget>[];
    int gi = 0;
    for (final g in _menuGroups) {
      if (g.title.isNotEmpty) {
        w.add(Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            g.title,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        ));
      }
      for (final item in g.items) {
        final idx = gi;
        final sel = _selectedIndex == idx;
        w.add(ListTile(
          selected: sel,
          selectedTileColor: theme.colorScheme.primaryContainer.withOpacity(0.3),
          leading: Icon(item.icon, size: 20, color: sel ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant),
          title: Text(item.label, style: TextStyle(fontSize: 13, fontWeight: sel ? FontWeight.w600 : FontWeight.normal)),
          dense: true,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          onTap: () => setState(() => _selectedIndex = idx),
        ));
        gi++;
      }
    }
    return w;
  }

  Widget _buildContent(ThemeData theme) {
    return switch (_allItems[_selectedIndex].label) {
      // ─── Operational Screens (new full-featured) ───
      'Dashboard' => _overview(theme, ref.watch(adminStatsProvider)),
      'Users' => const AdminUsersScreen(),
      'Sellers' => const AdminSellersScreen(),
      'Orders' => const AdminOrdersScreen(),
      'Payments' => const AdminPaymentsScreen(),
      'Payouts' => const AdminPayoutsScreen(),
      'Subscriptions' => const AdminSubscriptionsScreen(),
      'Verifications' => const AdminVerificationsScreen(),
      'Fraud Reports' => const AdminFraudReportsScreen(),
      'Wallets' => const AdminWalletsScreen(),
      'Moderation' => const AdminModerationScreen(),
      'Drivers' => const AdminDriversScreen(),
      'Analytics' => const AdminAnalyticsScreen(),
      'Social Commerce' => const AdminSocialCommerceScreen(),
      'Seller Growth' => const AdminSellerGrowthScreen(),
      'Rewards' => const AdminRewardsScreen(),
      'Vehicles' => const AdminVehiclesScreen(),
      'Jobs Ecosystem' => const AdminJobsEcosystemScreen(),
      'Services Ecosystem' => const AdminServicesScreen(),
      // ─── Legacy inline views ───
      'Products' => _products(theme),
      'Ads' => _ads(theme),
      'Promotions' => _promos(theme),
      'Coupons' => _coupons(theme),
      'Revenue' => _revenue(theme),
      'Job Seekers' => _jobSeekers(theme),
      'Employers' => _employers(theme),
      'Security' => _paySecurity(theme),
      'Audit Log' => _payAudit(theme),
      _ => _overview(theme, ref.watch(adminStatsProvider)),
    };
  }

  // ═══ Dashboard ═══
  Widget _overview(ThemeData theme, AsyncValue<AdminStats> a) {
    return a.when(
      data: (s) => RefreshIndicator(
        onRefresh: () async => _refreshAll(),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.6,
            children: [
              _sc('Total Users', s.totalUsers.toString(), Icons.people, Colors.blue, theme),
              _sc('Sellers', s.totalSellers.toString(), Icons.store, Colors.green, theme),
              _sc('Buyers', s.totalBuyers.toString(), Icons.shopping_cart, Colors.orange, theme),
              _sc('Active Products', s.activeProducts.toString(), Icons.inventory, Colors.purple, theme),
              _sc('Total Orders', s.totalOrders.toString(), Icons.receipt, Colors.teal, theme),
              _sc('Pending Orders', s.pendingOrders.toString(), Icons.pending, Colors.red, theme),
              _sc('Completed', s.completedOrders.toString(), Icons.check_circle, Colors.green.shade700, theme),
              _sc('GMV', '${s.totalGmv.toStringAsFixed(0)} KES', Icons.attach_money, Colors.amber.shade800, theme),
              _sc('Active Ads', s.activeAds.toString(), Icons.campaign, Colors.deepPurple, theme),
              _sc('Active Promos', s.activePromotions.toString(), Icons.trending_up, Colors.indigo, theme),
              _sc('Active Drivers', s.activeDrivers.toString(), Icons.local_shipping, Colors.brown, theme),
              _sc('Active Subs', s.activeSubscriptions.toString(), Icons.card_membership, Colors.deepOrange, theme),
              _sc('Pending Moderation', s.pendingModeration.toString(), Icons.shield, Colors.orangeAccent, theme),
              _sc('Failed Payments', s.failedPayments.toString(), Icons.warning, Colors.redAccent, theme),
            ],
          ),
          const SizedBox(height: 24),
          Text('Quick Actions', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(spacing: 12, runSpacing: 12, children: [
            _qa('Users', Icons.people, () => _navigateTo('Users')),
            _qa('Sellers', Icons.store, () => _navigateTo('Sellers')),
            _qa('Orders', Icons.receipt, () => _navigateTo('Orders')),
            _qa('Payments', Icons.payments, () => _navigateTo('Payments')),
            _qa('Payouts', Icons.account_balance_wallet, () => _navigateTo('Payouts')),
            _qa('Subscriptions', Icons.card_membership, () => _navigateTo('Subscriptions')),
            _qa('Verifications', Icons.verified_user, () => _navigateTo('Verifications')),
            _qa('Fraud Reports', Icons.report, () => _navigateTo('Fraud Reports')),
            _qa('Analytics', Icons.analytics, () => _navigateTo('Analytics')),
            _qa('Refresh All', Icons.sync, _refreshAll),
          ]),
        ]),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _err('Failed to load stats', _refreshAll),
    );
  }

  // ═══ Products ═══
  Widget _products(ThemeData t) {
    final a = ref.watch(adminProductsProvider(null));
    return _dt<Map<String, dynamic>>(t, 'All Products', a,
      columns: ['Product', 'Price', 'Seller', 'Status', 'Actions'],
      cb: (c, p) {
        final imgs = p['image_urls'] as List<dynamic>?;
        final img = (imgs != null && imgs.isNotEmpty) ? imgs.first as String : null;
        final name = p['name'] as String? ?? '';
        final cur = p['currency'] as String? ?? 'KES';
        final pr = (p['price'] as num?)?.toDouble() ?? 0;
        final sn = p['seller_name'] as String? ?? '';
        final av = p['is_available'] as bool? ?? false;
        final ms = p['moderation_status'] as String?;
        final id = p['id'] as String? ?? '';
        return [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: t.colorScheme.surfaceContainerHighest),
              child: img != null
                  ? ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.network(img, fit: BoxFit.cover))
                  : const Icon(Icons.image, size: 18, color: Colors.grey),
            ),
            const SizedBox(width: 8),
            Flexible(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis)),
          ]),
          Text('$cur ${pr.toStringAsFixed(0)}'),
          Text(sn),
          Text(av ? 'Active' : ms == 'rejected' ? 'Rejected' : 'Inactive'),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 18),
            onSelected: (act) {
              final r = ref.read(adminRepositoryProvider);
              if (act == 'approve') { r.approveProduct(id); }
              else if (act == 'reject') { r.rejectProduct(id, 'Moderated'); }
              else if (act == 'delete') { r.rejectProduct(id, 'Deleted'); }
              ref.invalidate(adminProductsProvider(null));
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'approve', child: Text('Approve')),
              const PopupMenuItem(value: 'reject', child: Text('Reject')),
              PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: Colors.red))),
            ],
          ),
        ];
      },
      rf: () => ref.invalidate(adminProductsProvider(null)),
    );
  }

  // ═══ Ads ═══
  Widget _ads(ThemeData t) {
    final a = ref.watch(adminAdsProvider(null));
    return Stack(children: [
      _dt<Map<String, dynamic>>(t, 'Advertisements', a,
        columns: ['Title', 'Placement', 'Country', 'Clicks/Impr', 'Budget', 'Status', 'Actions'],
        cb: (c, ad) {
          final id = ad['id'] as String? ?? '';
          final st = ad['status'] as String? ?? 'pending';
          return [
            Text(ad['title'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
            _chip(ad['placement'] as String? ?? '', Colors.grey),
            Text(ad['country_code'] as String? ?? ''),
            Text('${ad['clicks'] ?? 0} / ${ad['impressions'] ?? 0}'),
            Text('${ad['currency'] ?? 'KES'} ${((ad['budget'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)}'),
            _adStatusChip(st),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, size: 18),
              onSelected: (act) {
                final r = ref.read(adminRepositoryProvider);
                switch (act) {
                  case 'approve': r.approveAd(id);
                  case 'reject': r.rejectAd(id);
                  case 'pause': r.pauseAd(id);
                  case 'resume': r.resumeAd(id);
                }
                ref.invalidate(adminAdsProvider(null));
              },
              itemBuilder: (_) => [
                if (st == 'pending') const PopupMenuItem(value: 'approve', child: Text('Approve')),
                if (st == 'pending') PopupMenuItem(value: 'reject', child: Text('Reject', style: TextStyle(color: Colors.red))),
                if (st == 'active') const PopupMenuItem(value: 'pause', child: Text('Pause')),
                if (st == 'paused') const PopupMenuItem(value: 'resume', child: Text('Resume')),
              ],
            ),
          ];
        },
        rf: () => ref.invalidate(adminAdsProvider(null)),
      ),
      Positioned(bottom: 16, right: 16, child: FloatingActionButton.extended(
        heroTag: 'createAd',
        onPressed: _showCreateAd,
        icon: const Icon(Icons.add),
        label: const Text('Create Ad'),
      )),
    ]);
  }

  void _showCreateAd() {
    final t1 = TextEditingController();
    final t2 = TextEditingController();
    final t3 = TextEditingController();
    final t4 = TextEditingController();
    final t5 = TextEditingController();
    String pl = 'home_banner', co = 'KE';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Advertisement'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: t1, decoration: const InputDecoration(labelText: 'Title', hintText: 'Shop Malawi Crafts')),
            const SizedBox(height: 12),
            TextField(controller: t2, decoration: const InputDecoration(labelText: 'Image URL', hintText: 'https://...')),
            const SizedBox(height: 12),
            TextField(controller: t3, decoration: const InputDecoration(labelText: 'Target URL', hintText: 'https://weafrica.app/...')),
            const SizedBox(height: 12),
            TextField(controller: t4, decoration: const InputDecoration(labelText: 'Advertiser Name', hintText: 'Company name')),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: pl,
              decoration: const InputDecoration(labelText: 'Placement'),
              items: const [
                DropdownMenuItem(value: 'home_banner', child: Text('Home Banner')),
                DropdownMenuItem(value: 'category_banner', child: Text('Category Banner')),
                DropdownMenuItem(value: 'search_banner', child: Text('Search Banner')),
                DropdownMenuItem(value: 'sponsored_product', child: Text('Sponsored Product')),
                DropdownMenuItem(value: 'splash_ad', child: Text('Splash Ad')),
              ],
              onChanged: (v) { if (v != null) pl = v; },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: co,
              decoration: const InputDecoration(labelText: 'Country'),
              items: const [
                DropdownMenuItem(value: 'KE', child: Text('Kenya')),
                DropdownMenuItem(value: 'MW', child: Text('Malawi')),
                DropdownMenuItem(value: 'UG', child: Text('Uganda')),
                DropdownMenuItem(value: 'TZ', child: Text('Tanzania')),
              ],
              onChanged: (v) { if (v != null) co = v; },
            ),
            const SizedBox(height: 12),
            TextField(controller: t5, decoration: const InputDecoration(labelText: 'Budget', hintText: '50000'), keyboardType: TextInputType.number),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              await ref.read(adminRepositoryProvider).createAdvertisement({
                'title': t1.text,
                'image_url': t2.text,
                'target_url': t3.text,
                'advertiser_name': t4.text,
                'placement': pl,
                'country_code': co,
                'budget': double.tryParse(t5.text) ?? 0,
                'currency': co == 'MW' ? 'MWK' : 'KES',
                'status': 'pending',
              });
              if (ctx.mounted) Navigator.pop(ctx);
              ref.invalidate(adminAdsProvider(null));
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  // ═══ Promos ═══
  Widget _promos(ThemeData t) {
    final a = ref.watch(adminPromotionsProvider(null));
    return Stack(children: [
      _dt<Map<String, dynamic>>(t, 'Product Promotions', a,
        columns: ['Product ID', 'Type', 'Seller', 'Paid', 'Priority', 'Status', 'Actions'],
        cb: (c, p) {
          final id = p['id'] as String? ?? '';
          final pid = p['product_id'] as String? ?? '';
          final pt = p['promotion_type'] as String? ?? '';
          final st = p['status'] as String? ?? '';
          return [
            Text('#${pid.length > 8 ? pid.substring(0, 8) : pid}'),
            _chip(pt.replaceAll('_', ' '), Colors.indigo),
            Text(p['seller_id'] as String? ?? ''),
            Text('${p['currency'] ?? 'KES'} ${((p['amount_paid'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)}'),
            Text(p['priority_score']?.toString() ?? ''),
            _statusChip(st),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, size: 18),
              onSelected: (act) {
                if (act == 'cancel') ref.read(adminRepositoryProvider).cancelPromotion(id);
                ref.invalidate(adminPromotionsProvider(null));
              },
              itemBuilder: (_) => [
                if (st == 'active') PopupMenuItem(value: 'cancel', child: Text('Cancel', style: TextStyle(color: Colors.red))),
              ],
            ),
          ];
        },
        rf: () => ref.invalidate(adminPromotionsProvider(null)),
      ),
      Positioned(bottom: 16, right: 16, child: FloatingActionButton.extended(
        heroTag: 'createPromo',
        onPressed: _showCreatePromo,
        icon: const Icon(Icons.add),
        label: const Text('Create Promotion'),
      )),
    ]);
  }

  void _showCreatePromo() {
    final t1 = TextEditingController();
    final t2 = TextEditingController();
    final t3 = TextEditingController();
    String pt = 'homepage_featured';
    int pr = 100;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Promotion'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: t1, decoration: const InputDecoration(labelText: 'Product ID', hintText: 'product-01')),
            const SizedBox(height: 12),
            TextField(controller: t2, decoration: const InputDecoration(labelText: 'Seller ID', hintText: 'seller-mw-01')),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: pt,
              decoration: const InputDecoration(labelText: 'Promotion Type'),
              items: const [
                DropdownMenuItem(value: 'homepage_featured', child: Text('Homepage Featured')),
                DropdownMenuItem(value: 'category_top', child: Text('Category Top')),
                DropdownMenuItem(value: 'urgent_boost', child: Text('Urgent Boost')),
                DropdownMenuItem(value: 'search_boost', child: Text('Search Boost')),
                DropdownMenuItem(value: 'city_boost', child: Text('City Boost')),
              ],
              onChanged: (v) { if (v != null) pt = v; },
            ),
            const SizedBox(height: 12),
            TextField(controller: t3, decoration: const InputDecoration(labelText: 'Amount', hintText: '5000'), keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: pr,
              decoration: const InputDecoration(labelText: 'Priority'),
              items: const [
                DropdownMenuItem(value: 50, child: Text('Low (50)')),
                DropdownMenuItem(value: 100, child: Text('Normal (100)')),
                DropdownMenuItem(value: 200, child: Text('High (200)')),
                DropdownMenuItem(value: 300, child: Text('Top (300)')),
              ],
              onChanged: (v) { if (v != null) pr = v; },
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              await ref.read(adminRepositoryProvider).createPromotion({
                'product_id': t1.text,
                'seller_id': t2.text,
                'promotion_type': pt,
                'amount_paid': double.tryParse(t3.text) ?? 0,
                'currency': 'MWK',
                'priority_score': pr,
                'status': 'active',
              });
              if (ctx.mounted) Navigator.pop(ctx);
              ref.invalidate(adminPromotionsProvider(null));
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  // ═══ Coupons ═══
  Widget _coupons(ThemeData t) {
    final a = ref.watch(adminCouponsProvider(null));
    return Stack(children: [
      _dt<Map<String, dynamic>>(t, 'Coupons', a,
        columns: ['Code', 'Type', 'Value', 'Used/Limit', 'Active', 'Expires', 'Actions'],
        cb: (c, cp) {
          final id = cp['id'] as String? ?? '';
          final ia = cp['is_active'] as bool? ?? false;
          return [
            Text(cp['code'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'monospace')),
            Text(cp['discount_type'] as String? ?? ''),
            Text('${cp['discount_value']} ${cp['discount_type'] == 'percentage' ? '%' : cp['currency'] ?? ''}'),
            Text('${cp['usage_count'] ?? 0} / ${cp['usage_limit'] ?? 0}'),
            Switch(
              value: ia,
              onChanged: (v) {
                ref.read(adminRepositoryProvider).toggleCoupon(id, v);
                ref.invalidate(adminCouponsProvider(null));
              },
            ),
            Text(cp['end_date'] != null ? _fmt(DateTime.tryParse(cp['end_date'] as String) ?? DateTime.now()) : ''),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, size: 18),
              onSelected: (act) {
                if (act == 'toggle') ref.read(adminRepositoryProvider).toggleCoupon(id, !ia);
                ref.invalidate(adminCouponsProvider(null));
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'toggle', child: Text(ia ? 'Deactivate' : 'Activate')),
              ],
            ),
          ];
        },
        rf: () => ref.invalidate(adminCouponsProvider(null)),
      ),
      Positioned(bottom: 16, right: 16, child: FloatingActionButton.extended(
        heroTag: 'createCoupon',
        onPressed: _showCreateCoupon,
        icon: const Icon(Icons.add),
        label: const Text('Create Coupon'),
      )),
    ]);
  }

  void _showCreateCoupon() {
    final t1 = TextEditingController();
    final t2 = TextEditingController();
    final t3 = TextEditingController();
    final t4 = TextEditingController();
    String dt = 'percentage';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Coupon'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: t1, decoration: const InputDecoration(labelText: 'Code', hintText: 'WELCOME2026')),
            const SizedBox(height: 12),
            TextField(controller: t2, decoration: const InputDecoration(labelText: 'Description', hintText: 'Welcome discount')),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: dt,
              decoration: const InputDecoration(labelText: 'Discount Type'),
              items: const [
                DropdownMenuItem(value: 'percentage', child: Text('Percentage (%)')),
                DropdownMenuItem(value: 'fixed_amount', child: Text('Fixed Amount')),
                DropdownMenuItem(value: 'free_delivery', child: Text('Free Delivery')),
              ],
              onChanged: (v) { if (v != null) dt = v; },
            ),
            const SizedBox(height: 12),
            TextField(controller: t3, decoration: const InputDecoration(labelText: 'Discount Value', hintText: '50'), keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            TextField(controller: t4, decoration: const InputDecoration(labelText: 'Usage Limit', hintText: '100'), keyboardType: TextInputType.number),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              await ref.read(adminRepositoryProvider).createCoupon({
                'code': t1.text.toUpperCase(),
                'description': t2.text,
                'discount_type': dt,
                'discount_value': double.tryParse(t3.text) ?? 0,
                'usage_limit': int.tryParse(t4.text) ?? 100,
                'is_active': true,
                'currency': 'MWK',
              });
              if (ctx.mounted) Navigator.pop(ctx);
              ref.invalidate(adminCouponsProvider(null));
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  // ═══ Revenue ═══
  Widget _revenue(ThemeData t) {
    final ra = ref.watch(adminRevenueProvider(null));
    final ca = ref.watch(adminCommissionsProvider);
    return Column(children: [
      Expanded(
        flex: 1,
        child: _dt<Map<String, dynamic>>(t, 'Platform Revenue', ra,
          columns: ['Type', 'Amount', 'Country', 'Status', 'Date', 'Actions'],
          cb: (c, r) {
            final id = r['id'] as String? ?? '';
            final st = r['status'] as String? ?? '';
            return [
              _chip(r['revenue_type'] as String? ?? '', Colors.teal),
              Text('${r['currency'] ?? 'KES'} ${((r['amount'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)}'),
              Text(r['country_code'] as String? ?? ''),
              _statusChip(st),
              Text(r['created_at'] != null ? _fmt(DateTime.tryParse(r['created_at'] as String) ?? DateTime.now()) : ''),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, size: 18),
                onSelected: (act) {
                  if (act == 'settle') ref.read(adminRepositoryProvider).processPayout(id);
                  ref.invalidate(adminRevenueProvider(null));
                },
                itemBuilder: (_) => [
                  if (st == 'pending') const PopupMenuItem(value: 'settle', child: Text('Mark Settled')),
                ],
              ),
            ];
          },
          rf: () => ref.invalidate(adminRevenueProvider(null)),
        ),
      ),
      const Divider(height: 1),
      Expanded(
        flex: 1,
        child: _dt<Map<String, dynamic>>(t, 'Commission Rates', ca,
          columns: ['Country', 'Buyer Rate', 'Seller Rate', 'Min Charge', 'Status'],
          cb: (c, co) => [
            Text(co['country_code'] as String? ?? ''),
            Text('${co['buyer_rate'] ?? 0}%'),
            Text('${co['seller_rate'] ?? 0}%'),
            Text('${co['currency'] ?? 'KES'} ${((co['min_charge'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)}'),
            _chip((co['is_active'] as bool? ?? false) ? 'Active' : 'Inactive', (co['is_active'] as bool? ?? false) ? Colors.green : Colors.grey),
          ],
          rf: () {
            ref.invalidate(adminRevenueProvider(null));
            ref.invalidate(adminCommissionsProvider);
          },
        ),
      ),
    ]);
  }

  // ═══ Payment Security ═══
  Widget _paySecurity(ThemeData t) {
    final a = ref.watch(adminPaymentSecurityProvider(null));
    return _dt<Map<String, dynamic>>(t, 'Payment Security Alerts', a,
      columns: ['Alert Type', 'Severity', 'Amount', 'Description', 'Status', 'Actions'],
      cb: (c, s) {
        final id = s['id'] as String? ?? '';
        final st = s['status'] as String? ?? '';
        final sev = s['severity'] as String? ?? 'medium';
        return [
          _chip(s['alert_type'] as String? ?? '', Colors.deepOrange),
          _chip(sev.toUpperCase(), sev == 'critical' ? Colors.red : sev == 'high' ? Colors.deepOrange : sev == 'medium' ? Colors.orange : Colors.blue),
          Text('${s['currency'] ?? 'KES'} ${((s['amount'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)}'),
          Text(s['description'] as String? ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
          _statusChip(st),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 18),
            onSelected: (act) {
              final r = ref.read(adminRepositoryProvider);
              if (act == 'resolve') r.resolveSecurityAlert(id, 'resolved', 'Admin resolved');
              else if (act == 'dismiss') r.resolveSecurityAlert(id, 'dismissed', 'Admin dismissed');
              else if (act == 'investigate') r.resolveSecurityAlert(id, 'investigating', 'Under investigation');
              ref.invalidate(adminPaymentSecurityProvider(null));
            },
            itemBuilder: (_) => [
              if (st == 'open') const PopupMenuItem(value: 'investigate', child: Text('Investigate')),
              if (st != 'resolved') const PopupMenuItem(value: 'resolve', child: Text('Resolve')),
              if (st != 'dismissed') PopupMenuItem(value: 'dismiss', child: Text('Dismiss', style: TextStyle(color: Colors.red))),
            ],
          ),
        ];
      },
      rf: () => ref.invalidate(adminPaymentSecurityProvider(null)),
    );
  }

  // ═══ Audit Log ═══
  Widget _payAudit(ThemeData t) {
    final a = ref.watch(adminPaymentAuditLogProvider(null));
    return _dt<Map<String, dynamic>>(t, 'Payment Audit Log', a,
      columns: ['Admin', 'Action', 'Entity', 'Amount', 'Reason', 'Date'],
      cb: (c, l) => [
        Text(l['admin_email'] as String? ?? ''),
        _chip(l['action'] as String? ?? '', Colors.blueGrey),
        Text(l['entity_type'] as String? ?? ''),
        Text('${l['currency'] ?? 'KES'} ${((l['amount'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)}'),
        Text(l['reason'] as String? ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
        Text(l['created_at'] != null ? _fmt(DateTime.tryParse(l['created_at'] as String) ?? DateTime.now()) : ''),
      ],
      rf: () => ref.invalidate(adminPaymentAuditLogProvider(null)),
    );
  }

  // ═══ Vehicles ═══
  Widget _vehicles(ThemeData t) {
    final a = ref.watch(adminVehiclesProvider(null));
    return _dt<Map<String, dynamic>>(t, 'Vehicle Listings', a,
      columns: ['Vehicle', 'Year', 'Price', 'Mileage', 'Seller', 'Status', 'Actions'],
      cb: (c, v) {
        final id = v['id'] as String? ?? '';
        final mk = v['make'] as String? ?? '';
        final md = v['model'] as String? ?? '';
        final yr = v['year'] as int? ?? 0;
        final pr = (v['price'] as num?)?.toDouble() ?? 0;
        final cu = v['currency'] as String? ?? 'KES';
        final mi = v['mileage_km'] as int? ?? 0;
        final sold = v['is_sold'] as bool? ?? false;
        final ms = v['moderation_status'] as String? ?? 'pending';
        final iff = v['is_featured'] as bool? ?? false;
        return [
          Text('$mk $md', style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(yr.toString()),
          Text('$cu ${pr.toStringAsFixed(0)}'),
          Text('${mi.toString()} km'),
          Text(v['seller_name'] as String? ?? ''),
          Row(mainAxisSize: MainAxisSize.min, children: [
            _statusChip(sold ? 'sold' : ms),
            if (iff) ...[const SizedBox(width: 4), _chip('Featured', Colors.amber)],
          ]),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 18),
            onSelected: (act) {
              final r = ref.read(adminRepositoryProvider);
              switch (act) {
                case 'approve': r.approveVehicle(id);
                case 'reject': r.rejectVehicle(id, 'Moderated');
                case 'mark_sold': r.markVehicleSold(id);
                case 'feature': r.featureVehicle(id, true);
                case 'unfeature': r.featureVehicle(id, false);
              }
              ref.invalidate(adminVehiclesProvider(null));
            },
            itemBuilder: (_) => [
              if (ms == 'pending') const PopupMenuItem(value: 'approve', child: Text('Approve')),
              if (ms == 'pending') PopupMenuItem(value: 'reject', child: Text('Reject', style: TextStyle(color: Colors.red))),
              if (!sold) const PopupMenuItem(value: 'mark_sold', child: Text('Mark as Sold')),
              if (iff) const PopupMenuItem(value: 'unfeature', child: Text('Remove Feature')),
              if (!iff) const PopupMenuItem(value: 'feature', child: Text('Feature Vehicle')),
            ],
          ),
        ];
      },
      rf: () => ref.invalidate(adminVehiclesProvider(null)),
    );
  }

  // ═══ Jobs ═══
  Widget _jobs(ThemeData t) {
    final a = ref.watch(adminJobsProvider(null));
    return _dt<Map<String, dynamic>>(t, 'Job Posts', a,
      columns: ['Title', 'Company', 'Type', 'Salary', 'Location', 'Status', 'Actions'],
      cb: (c, j) {
        final id = j['id'] as String? ?? '';
        final ms = j['moderation_status'] as String? ?? 'pending';
        final iff = j['is_featured'] as bool? ?? false;
        return [
          Text(j['title'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(j['company_name'] as String? ?? ''),
          _chip(j['job_type'] as String? ?? '', Colors.indigo),
          Text(j['salary'] as String? ?? 'Negotiable'),
          Text(j['location'] as String? ?? ''),
          _statusChip(ms),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 18),
            onSelected: (act) {
              final r = ref.read(adminRepositoryProvider);
              switch (act) {
                case 'approve': r.approveJob(id);
                case 'reject': r.rejectJob(id, 'Moderated');
                case 'feature': r.featureJob(id, true);
                case 'unfeature': r.featureJob(id, false);
              }
              ref.invalidate(adminJobsProvider(null));
            },
            itemBuilder: (_) => [
              if (ms == 'pending') const PopupMenuItem(value: 'approve', child: Text('Approve')),
              if (ms == 'pending') PopupMenuItem(value: 'reject', child: Text('Reject', style: TextStyle(color: Colors.red))),
              if (iff) const PopupMenuItem(value: 'unfeature', child: Text('Remove Feature')),
              if (!iff) const PopupMenuItem(value: 'feature', child: Text('Feature Job')),
            ],
          ),
        ];
      },
      rf: () => ref.invalidate(adminJobsProvider(null)),
    );
  }

  // ═══ Job Seekers ═══
  Widget _jobSeekers(ThemeData t) {
    final a = ref.watch(adminJobSeekersProvider(null));
    return _dt<Map<String, dynamic>>(t, 'Job Seekers', a,
      columns: ['Name', 'Skills', 'Experience', 'Location', 'Verified', 'Status', 'Actions'],
      cb: (c, s) {
        final id = s['id'] as String? ?? '';
        final sk = s['skills'] as List<dynamic>?;
        final iff = s['is_featured'] as bool? ?? false;
        final vl = s['verification_level'] as String? ?? 'none';
        final ia = s['is_active'] as bool? ?? true;
        return [
          Text(s['display_name'] as String? ?? ''),
          Text(sk?.take(3).join(', ') ?? ''),
          Text('${s['years_experience'] ?? 0} yrs'),
          Text(s['location'] as String? ?? ''),
          _chip(vl == 'verified' ? 'Verified' : 'Unverified', vl == 'verified' ? Colors.green : Colors.grey),
          Row(mainAxisSize: MainAxisSize.min, children: [
            _chip(ia ? 'Active' : 'Blocked', ia ? Colors.green : Colors.red),
            if (iff) ...[const SizedBox(width: 4), _chip('Featured', Colors.amber)],
          ]),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 18),
            onSelected: (act) {
              final r = ref.read(adminRepositoryProvider);
              switch (act) {
                case 'verify': r.verifyJobSeeker(id);
                case 'feature': r.featureJobSeeker(id, true);
                case 'unfeature': r.featureJobSeeker(id, false);
                case 'block': r.blockJobSeeker(id);
              }
              ref.invalidate(adminJobSeekersProvider(null));
            },
            itemBuilder: (_) => [
              if (vl != 'verified') const PopupMenuItem(value: 'verify', child: Text('Verify Identity')),
              if (iff) const PopupMenuItem(value: 'unfeature', child: Text('Remove Feature')),
              if (!iff) const PopupMenuItem(value: 'feature', child: Text('Feature Profile')),
              if (ia) PopupMenuItem(value: 'block', child: Text('Block', style: TextStyle(color: Colors.red))),
            ],
          ),
        ];
      },
      rf: () => ref.invalidate(adminJobSeekersProvider(null)),
    );
  }

  // ═══ Employers ═══
  Widget _employers(ThemeData t) {
    final a = ref.watch(adminEmployersProvider(null));
    return _dt<Map<String, dynamic>>(t, 'Employers', a,
      columns: ['Company', 'Industry', 'Size', 'Jobs', 'Country', 'Verified', 'Status', 'Actions'],
      cb: (c, e) {
        final id = e['id'] as String? ?? '';
        final iv = e['is_verified'] as bool? ?? false;
        final iff = e['is_featured'] as bool? ?? false;
        final ia = e['is_active'] as bool? ?? true;
        return [
          Text(e['company_name'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(e['industry'] as String? ?? ''),
          Text(e['company_size'] as String? ?? ''),
          Text('${e['active_jobs'] ?? 0} / ${e['total_jobs_posted'] ?? 0}'),
          Text(e['country_code'] as String? ?? ''),
          _chip(iv ? 'Verified' : 'Unverified', iv ? Colors.green : Colors.grey),
          Row(mainAxisSize: MainAxisSize.min, children: [
            _chip(ia ? 'Active' : 'Blocked', ia ? Colors.green : Colors.red),
            if (iff) ...[const SizedBox(width: 4), _chip('Featured', Colors.amber)],
          ]),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 18),
            onSelected: (act) {
              final r = ref.read(adminRepositoryProvider);
              switch (act) {
                case 'verify': r.verifyEmployer(id);
                case 'feature': r.featureEmployer(id, true);
                case 'unfeature': r.featureEmployer(id, false);
                case 'block': r.blockEmployer(id);
              }
              ref.invalidate(adminEmployersProvider(null));
            },
            itemBuilder: (_) => [
              if (!iv) const PopupMenuItem(value: 'verify', child: Text('Verify Company')),
              if (iff) const PopupMenuItem(value: 'unfeature', child: Text('Remove Feature')),
              if (!iff) const PopupMenuItem(value: 'feature', child: Text('Feature Employer')),
              if (ia) PopupMenuItem(value: 'block', child: Text('Block', style: TextStyle(color: Colors.red))),
            ],
          ),
        ];
      },
      rf: () => ref.invalidate(adminEmployersProvider(null)),
    );
  }

  // ═══ Reusable ═══
  Widget _sc(String l, String v, IconData i, Color c, ThemeData t) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(i, color: c, size: 24),
        const Spacer(),
        Text(v, style: t.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: c)),
        const SizedBox(height: 4),
        Text(l, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
      ]),
    ),
  );

  Widget _qa(String l, IconData i, VoidCallback o) => ActionChip(avatar: Icon(i, size: 18), label: Text(l), onPressed: o);

  Widget _err(String m, VoidCallback r) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.error_outline, size: 48),
      const SizedBox(height: 16),
      Text(m),
      const SizedBox(height: 12),
      LoadingButton(isLoading: false, onPressed: r, label: 'Retry', width: 120, height: 40),
    ]),
  );

  Widget _statusChip(String s) {
    final (l, c) = switch (s) {
      'confirmed' || 'completed' => ('Confirmed', Colors.blue),
      'processing' => ('Processing', Colors.purple),
      'shipped' || 'in_transit' => ('Shipped', Colors.teal),
      'delivered' => ('Delivered', Colors.green),
      'cancelled' => ('Cancelled', Colors.red),
      'disputed' => ('Disputed', Colors.red.shade900),
      'active' => ('Active', Colors.green),
      'expired' => ('Expired', Colors.grey),
      'failed' => ('Failed', Colors.red),
      'settled' => ('Settled', Colors.green),
      _ => ('Pending', Colors.orange),
    };
    return _chip(l, c);
  }

  Widget _adStatusChip(String s) {
    final (l, c) = switch (s) {
      'active' => ('Active', Colors.green),
      'paused' => ('Paused', Colors.orange),
      'expired' => ('Expired', Colors.grey),
      'rejected' => ('Rejected', Colors.red),
      _ => ('Pending', Colors.blue),
    };
    return _chip(l, c);
  }

  Widget _chip(String l, Color c) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: c.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
    child: Text(l, style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w600)),
  );

  Widget _dt<T>(ThemeData t, String title, AsyncValue<List<T>> av,
      {required List<String> columns, required List<Widget> Function(BuildContext, T) cb, required VoidCallback rf}) {
    return av.when(
      data: (items) {
        if (items.isEmpty) {
          return Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.inbox, size: 48, color: t.colorScheme.onSurfaceVariant),
              const SizedBox(height: 12),
              Text('No data found', style: t.textTheme.titleMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 16),
              LoadingButton(isLoading: false, onPressed: rf, label: 'Refresh', width: 140, height: 40),
            ]),
          );
        }
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text('$title (${items.length})', style: t.textTheme.titleSmall),
              const Spacer(),
              IconButton(icon: const Icon(Icons.refresh, size: 20), tooltip: 'Refresh', onPressed: rf),
            ]),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(t.colorScheme.surfaceContainerHighest),
                  columnSpacing: 16,
                  columns: columns.map((c) => DataColumn(label: Text(c, style: const TextStyle(fontWeight: FontWeight.w600)))).toList(),
                  rows: items.map((item) => DataRow(cells: cb(context, item).map((w) => DataCell(w)).toList())).toList(),
                ),
              ),
            ),
          ]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _err('Error: $e', rf),
    );
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';
}