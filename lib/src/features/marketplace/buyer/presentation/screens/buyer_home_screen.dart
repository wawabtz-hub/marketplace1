import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../product/domain/entities/product.dart';
import '../../../product/presentation/providers/nearby_feed_provider.dart';
import '../../../recommendations/presentation/providers/recommendation_provider.dart';

class BuyerHomeScreen extends ConsumerStatefulWidget {
  const BuyerHomeScreen({super.key});

  @override
  ConsumerState<BuyerHomeScreen> createState() => _BuyerHomeScreenState();
}

class _BuyerHomeScreenState extends ConsumerState<BuyerHomeScreen> {
  final ScrollController _featuredCtrl = ScrollController();
  Timer? _featuredTimer;

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      ref.read(nearbyFeedNotifierProvider.notifier).loadRealData(ref, 'MW');
      ref.read(recommendationProvider.notifier).loadTrending();
    });

    _featuredTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_featuredCtrl.hasClients) return;

      final max = _featuredCtrl.position.maxScrollExtent;
      final current = _featuredCtrl.offset;
      final next = current + 140;

      _featuredCtrl.animateTo(
        next >= max ? 0 : next,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _featuredTimer?.cancel();
    _featuredCtrl.dispose();
    super.dispose();
  }


  static const Color green = Color(0xFF59C52F);

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(nearbyFeedNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _topBar(context)),
            SliverToBoxAdapter(child: _locationRow()),
            SliverToBoxAdapter(child: _heroBanner()),
            SliverToBoxAdapter(child: _quickFilters()),
            SliverToBoxAdapter(child: _sectionTitle(context, 'Featured ads', 'See all', '/electronics')),
            SliverToBoxAdapter(child: _featuredAds()),
            SliverToBoxAdapter(child: _divider()),
            SliverToBoxAdapter(child: _sectionTitle(context, 'Trending categories', 'All categories', '/categories')),
            SliverToBoxAdapter(child: _categoryGrid(context)),
            SliverToBoxAdapter(child: _divider()),
            SliverToBoxAdapter(child: _sectionTitle(context, 'Available online', 'See all', '/electronics')),
            SliverToBoxAdapter(child: _availableOnline()),
            SliverToBoxAdapter(child: _divider()),
            SliverToBoxAdapter(child: _sectionTitle(context, 'Popular searches', '', '')),
            SliverToBoxAdapter(child: _popularSearches()),
            SliverToBoxAdapter(child: _divider()),
            SliverToBoxAdapter(child: _sectionTitle(context, 'Car parts, auto spares & accessories', 'Shop all', '/vehicles/auto-parts')),
            SliverToBoxAdapter(child: _autoPartsSection()),
            SliverToBoxAdapter(child: _divider()),
            SliverToBoxAdapter(child: _sectionTitle(context, 'Jobs', 'Browse all', '/jobs')),
            SliverToBoxAdapter(child: _jobsSection()),
            SliverToBoxAdapter(child: _divider()),
            SliverToBoxAdapter(child: _trustBanner()),
            SliverToBoxAdapter(child: _recommendationBar()),
            SliverToBoxAdapter(child: _sectionTitle(context, 'Latest ads near you', 'Shop all', '/vehicles')),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.32,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final product = feedState.filteredNearby[index];
                    return _productCard(product);
                  },
                  childCount: feedState.filteredNearby.length,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 110)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.large(
        backgroundColor: green,
        onPressed: () => _showPostOptions(context),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt, color: Colors.white),
            SizedBox(height: 3),
            Text('Post ad', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _bottomNav(),
    );
  }

  Widget _topBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(.12), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(28),
                onTap: () => _showSearchSheet(context),
                child: const Row(
                  children: [
                    SizedBox(width: 18),
                    Icon(Icons.search, color: green, size: 26),
                    SizedBox(width: 14),
                    Text('Search WeAfrica', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          InkWell(
            onTap: () => _showAllCategories(context),
            child: const Column(
              children: [
                Icon(Icons.apps, color: green, size: 42),
                Text('Menu', style: TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _locationRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
      child: InkWell(
        onTap: () => context.push('/location-settings'),
        borderRadius: BorderRadius.circular(12),
        child: const Row(
          children: [
            Expanded(child: Divider()),
            SizedBox(width: 6),
            Text('Results in ', style: TextStyle(fontSize: 12, color: Colors.grey)),
            Text('Lilongwe, Malawi', style: TextStyle(fontSize: 12, color: green, fontWeight: FontWeight.bold)),
            SizedBox(width: 6),
            Icon(Icons.location_pin, color: green),
            SizedBox(width: 6),
            Expanded(child: Divider()),
          ],
        ),
      ),
    );
  }


  Widget _heroBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 18),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D7C4A), Color(0xFF59C52F)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'Welcome to WeAfrica\n', style: TextStyle(color: Colors.white, fontSize: 11)),
                  TextSpan(text: 'Buy, sell, work & grow locally', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
          ),
          Icon(Icons.public, color: Colors.white, size: 58),
        ],
      ),
    );
  }

  Widget _quickFilters() {
    final items = [
      'Used items',
      'Secondhand phones',
      'Used vehicles',
      'Urgent sales',
      'Verified sellers',
      'Near me',
    ];
    return SizedBox(
      height: 48,
      child: ListView.separated(
        controller: _featuredCtrl,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => ActionChip(
          backgroundColor: Colors.white,
          side: BorderSide(color: green.withOpacity(.25)),
          avatar: Icon(
            i == 0
                ? Icons.autorenew
                : i == 1
                    ? Icons.phone_android
                    : i == 2
                        ? Icons.directions_car
                        : i == 3
                            ? Icons.flash_on
                            : i == 4
                                ? Icons.verified_user
                                : Icons.location_on,
            color: green,
            size: 18,
          ),
          label: Text(items[i], style: const TextStyle(fontWeight: FontWeight.w700)),
          onPressed: () {
            if (i == 0) context.push('/home-garden');
            if (i == 1) context.push('/phones-tablets');
            if (i == 2) context.push('/vehicles');
            if (i == 3) context.push('/electronics');
            if (i == 4) context.push('/business-verification');
            if (i == 5) context.push('/location-settings');
          },
        ),
      ),
    );
  }




  Widget _feedbackBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 22),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
      color: const Color(0xFFEFF9EA),
      child: const Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'Hey there\n', style: TextStyle(fontSize: 19)),
                  TextSpan(text: 'Do you like our app?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          CircleAvatar(radius: 43, backgroundColor: green, child: Icon(Icons.thumb_up_alt_outlined, color: Colors.white, size: 42)),
          SizedBox(width: 18),
          CircleAvatar(radius: 43, backgroundColor: green, child: Icon(Icons.thumb_down_alt_outlined, color: Colors.white, size: 42)),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title, String action, String route) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
      child: Row(
        children: [
          Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
          const Spacer(),
          InkWell(
            onTap: () => context.push(route),
            borderRadius: BorderRadius.circular(12),
            child: Row(
              children: [
                Text(action, style: const TextStyle(fontSize: 12, color: green, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, color: green, size: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _featuredAds() {
    return SizedBox(
      height: 165,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: ref.watch(nearbyFeedNotifierProvider).availableNowProducts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final product = ref.watch(nearbyFeedNotifierProvider).availableNowProducts[i];
          return SizedBox(width: 118, child: _productCard(product));
        },
      ),
    );
  }

  Widget _categoryGrid(BuildContext context) {
    final items = [
      ('Buy online', Icons.credit_card, const Color(0xFFBFEAF2)),
      ('Automotive\nVehicles', Icons.directions_car, const Color(0xFFFFF6BC)),
      ('Electronics', Icons.phone_android, const Color(0xFFF7C9D0)),
      ('Home & Garden', Icons.chair, const Color(0xFFB7E99E)),
      ('Property', Icons.home, const Color(0xFF95D86D)),
      ('All Categories', Icons.apps, const Color(0xFFE2E2E2)),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 3.8,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemBuilder: (_, i) {
          final item = items[i];
          return Container(
            decoration: BoxDecoration(color: item.$3, borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Icon(item.$2, size: 30, color: const Color(0xFF333333)),
                const SizedBox(width: 18),
                Expanded(child: Text(item.$1, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700))),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _availableOnline() {
    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 5,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) => Container(
          width: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E2E2)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: green.withOpacity(.15),
                child: Icon(
                  [Icons.person, Icons.store, Icons.build, Icons.local_shipping, Icons.handyman][i],
                  color: green,
                  size: 20,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                ['Seller 1', 'Shop 2', 'Service 3', 'Delivery 4', 'Repair 5'][i],
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _popularSearches() {
    final items = [
      ('Toyota', Icons.directions_car),
      ('iPhone', Icons.phone_iphone),
      ('Shoes', Icons.checkroom),
      ('Laptop', Icons.computer),
      ('House', Icons.home),
      ('Job', Icons.work),
      ('Fridge', Icons.kitchen),
      ('Sofa', Icons.chair),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: items.map((item) => ActionChip(
          avatar: Icon(item.$2, size: 18),
          label: Text(item.$1),
          onPressed: () => context.push('/electronics'),
        )).toList(),
      ),
    );
  }

  Widget _autoPartsSection() {
    final parts = [
      ('Tyres & Wheels', Icons.tire_repair),
      ('Engine Parts', Icons.engineering),
      ('Body Parts', Icons.car_repair),
      ('Accessories', Icons.auto_awesome),
    ];
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: parts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) => Container(
          width: 140,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E2E2)),
          ),
          child: InkWell(
            onTap: () => context.push('/vehicles/auto-parts'),
            borderRadius: BorderRadius.circular(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(parts[i].$2, color: green, size: 36),
                const SizedBox(height: 8),
                Text(parts[i].$1, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _jobsSection() {
    final jobs = [
      ('Driver', Icons.local_shipping),
      ('Security Guard', Icons.security),
      ('Cleaner', Icons.cleaning_services),
      ('Cook', Icons.restaurant),
      ('Sales Rep', Icons.trending_up),
    ];
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: jobs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) => Container(
          width: 150,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E2E2)),
          ),
          child: InkWell(
            onTap: () => context.push('/jobs'),
            borderRadius: BorderRadius.circular(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(jobs[i].$2, color: green, size: 32),
                const SizedBox(height: 8),
                Text(jobs[i].$1, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _trustBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 26),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF9EA),
        border: Border.all(color: green, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.verified_user_outlined, color: green, size: 54),
          SizedBox(width: 18),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'Build trust by verifying your identity\n', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  TextSpan(text: 'Get verified and make buying and selling safer.', style: TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _productCard(Product product) {
    

    return InkWell(
      onTap: () => context.push('/product/${product.id}'),
      borderRadius: BorderRadius.circular(10),
      child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE2E2E2)),
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              Container(
                height: 52,
                color: const Color(0xFFD7EAD2),
                child: Center(
                  child: Icon(
                    product.categoryName.toLowerCase().contains('vehicle')
                        ? Icons.directions_car
                        : product.categoryName.toLowerCase().contains('phone')
                            ? Icons.phone_iphone
                            : product.categoryName.toLowerCase().contains('fashion')
                                ? Icons.checkroom
                                : Icons.shopping_bag,
                    size: 42,
                    color: Colors.white,
                  ),
                ),
              ),
              Positioned(
                right: 4,
                top: 4,
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.white.withOpacity(.9),
                  child: const Icon(Icons.shopping_cart_outlined, color: Color(0xFF444444), size: 16),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 2, 6, 0),
            child: Text(product.price.toStringAsFixed(0), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 22,
                    child: ElevatedButton.icon(
                      onPressed: () => context.push('/chat/${product.id}'),
                      icon: const Icon(Icons.chat_bubble_outline, size: 12),
                      label: const Text('Chat', style: TextStyle(fontSize: 10)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                SizedBox(
                  width: 32,
                  height: 22,
                  child: ElevatedButton(
                    onPressed: () {
                      final user = ref.read(currentUserProvider);
                      if (user != null) {
                        ref.read(cartProvider(user.uid).notifier).addProduct(product);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${product.name} added to cart'),
                            duration: const Duration(seconds: 1),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                    child: const Icon(Icons.add_shopping_cart, size: 14),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 2, 6, 4),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 12),
                const SizedBox(width: 2),
                Expanded(
                  child: Text(product.location ?? 'Malawi', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  /// Intelligent recommendation bar powered by the recommendation engine.
  /// Shows "Recommended for you" or "Trending near you" based on user activity.
  Widget _recommendationBar() {
    final recState = ref.watch(recommendationProvider);

    if (recState.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(22),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final products = recState.recommendedForYou.isNotEmpty
        ? recState.recommendedForYou
        : recState.trendingProducts;

    if (products.isEmpty) return const SizedBox.shrink();

    final isPersonalized = recState.recommendedForYou.isNotEmpty;
    final label = isPersonalized ? 'Recommended for you' : 'Trending near you';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
          child: Row(
            children: [
              Icon(isPersonalized ? Icons.auto_awesome : Icons.trending_up, color: green, size: 22),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const Spacer(),
              TextButton(
                onPressed: () => context.push('/electronics'),
                child: const Text('See all', style: TextStyle(color: Color(0xFF59C52F))),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 165,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: products.length.clamp(0, 10),
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              return SizedBox(width: 140, child: _productCard(products[i]));
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _divider() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 20, 16, 26),
      child: Divider(thickness: 1),
    );
  }

  Widget _bottomNav() {
    return BottomAppBar(
      color: Colors.white,
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      child: SizedBox(
        height: 68,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: const [
            _NavItem(icon: Icons.home_outlined, label: 'Home', active: true, route: '/'),
            _NavItem(icon: Icons.shopping_cart_outlined, label: 'Cart', route: '/cart'),
            SizedBox(width: 78),
            _NavItem(icon: Icons.notifications_none, label: 'Updates', route: '/notifications'),
            _NavItem(icon: Icons.person_outline, label: 'Account', route: '/profile'),
          ],
        ),
      ),
    );
  }



  void _showSearchSheet(BuildContext context) {
    final searchCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            top: 8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Search WeAfrica', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              TextField(
                controller: searchCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search phones, cars, jobs, services...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onSubmitted: (value) {
                  Navigator.pop(context);
                  context.push('/electronics');
                },
              ),
              const SizedBox(height: 2),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(label: const Text('Phones'), onPressed: () { Navigator.pop(context); context.push('/phones-tablets'); }),
                  ActionChip(label: const Text('Cars'), onPressed: () { Navigator.pop(context); context.push('/vehicles'); }),
                  ActionChip(label: const Text('Jobs'), onPressed: () { Navigator.pop(context); context.push('/jobs'); }),
                  ActionChip(label: const Text('Services'), onPressed: () { Navigator.pop(context); context.push('/services'); }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAllCategories(BuildContext context) {
    final categories = [
      ('Vehicles', Icons.directions_car, '/vehicles'),
      ('Property', Icons.home_work, '/property'),
      ('Jobs', Icons.work, '/jobs'),
      ('Services', Icons.handyman, '/services'),
      ('Electronics', Icons.devices, '/electronics'),
      ('Fashion', Icons.checkroom, '/fashion'),
      ('Agriculture', Icons.agriculture, '/agriculture'),
      ('B2B', Icons.business_center, '/b2b'),
    ];

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(4),
          itemCount: categories.length + 1,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            if (i == 0) {
              return const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text('Menu', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              );
            }
            final c = categories[i - 1];
            return ListTile(
              leading: Icon(c.$2, color: green),
              title: Text(c.$1),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                context.push(c.$3);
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
          padding: const EdgeInsets.all(4),
          children: [
            const Text('Post on WeAfrica', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ListTile(leading: const Icon(Icons.shopping_bag), title: const Text('Sell Product'), onTap: () => context.push('/seller/add-product')),
            ListTile(leading: const Icon(Icons.bolt), title: const Text('Quick Sell'), onTap: () => context.push('/seller/quick-sell')),
            ListTile(leading: const Icon(Icons.work), title: const Text('Post Job'), onTap: () => context.push('/employer/post-job')),
            ListTile(leading: const Icon(Icons.badge), title: const Text('Create Job Seeker Profile'), onTap: () => context.push('/onboarding/job-seeker')),
          ],
        ),
      ),
    );
  }
}


class _MiniBadge extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MiniBadge({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF9EA),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: _BuyerHomeScreenState.green),
          const SizedBox(width: 3),
          Text(text, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: Color(0xFF2F7D1C))),
        ],
      ),
    );
  }
}



class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final String route;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.go(route),
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
        Icon(icon, color: active ? _BuyerHomeScreenState.green : Colors.grey, size: 28),
        const SizedBox(height: 3),
        Text(label, style: TextStyle(color: active ? const Color(0xFF333333) : Colors.grey, fontWeight: active ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}
