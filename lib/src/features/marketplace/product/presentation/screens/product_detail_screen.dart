import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../recommendations/presentation/providers/recommendation_provider.dart';
import '../../../recommendations/domain/entities/user_activity.dart';
import 'package:weafrica_marketplace/src/shared_widgets/recommendation_section.dart';
import '../../../recommendations/domain/entities/interest_profile.dart';
import '../../domain/entities/product.dart';
import '../providers/product_provider.dart';

class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productDetailProvider(productId));

    return Scaffold(
      body: productAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Failed to load product: $error')),
        data: (product) {
          if (product == null) {
            return const Center(child: Text('Product not found'));
          }

          // Track view activity
          Future.microtask(() {
            final user = ref.read(currentUserProvider);
            final userId = user?.uid ?? 'anonymous';
            ref.read(recommendationProvider.notifier).track(
              userId: userId,
              activityType: ActivityType.view,
              targetType: TargetType.product,
              targetId: product.id,
            );
          });

          return _ProductDetailBody(product: product);
        },
      ),
    );
  }
}

class _ProductDetailBody extends ConsumerWidget {
  const _ProductDetailBody({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final price = '${product.currency} ${product.price.toStringAsFixed(0)}';
    final location = product.area ?? product.location ?? 'Nearby';

    return Scaffold(
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.10),
                blurRadius: 18,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/chat/${product.id}'),
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('Chat'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: Colors.green, width: 1.5),
                    foregroundColor: Colors.green,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ref.read(cartProvider('guest').notifier).addProduct(product);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('\${product.name} added to cart')),
                    );
                  },
                  icon: const Icon(Icons.shopping_cart_outlined),
                  label: const Text('Cart'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => context.push('/checkout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    textStyle: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  child: const Text('Buy now'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(leading: BackButton(), 
            expandedHeight: 320,
            pinned: true,
            title: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            flexibleSpace: FlexibleSpaceBar(
              background: product.imageUrls.isEmpty
                  ? Container(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.image, size: 80),
                    )
                  : PageView.builder(
                      itemCount: product.imageUrls.length,
                      itemBuilder: (_, index) => Image.network(
                        product.imageUrls[index],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.broken_image, size: 80),
                        ),
                      ),
                    ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (product.isUrgent)
                        _Badge(
                          text: '⚡ ${product.urgencyLabel}',
                          color: Colors.red,
                        ),
                      if (product.pickupAvailableToday)
                        _Badge(text: '🟢 Available Today', color: Colors.green),
                      if (product.sellerOnline)
                        _Badge(text: 'Online Seller', color: Colors.blue),
                      if (product.isRealPhoto)
                        _Badge(text: 'Real Photo', color: Colors.teal),
                      if (product.isLowestPriceInArea)
                        _Badge(
                          text: 'Lowest Price Nearby',
                          color: Colors.orange,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    price,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 20),
                      const SizedBox(width: 6),
                      Expanded(child: Text(location)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  _SecurePaymentCard(price: price),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _ActionIcon(icon: Icons.favorite_border, label: 'Save'),
                      _ActionIcon(icon: Icons.share_outlined, label: 'Share'),
                      _ActionIcon(icon: Icons.flag_outlined, label: 'Report'),
                    ],
                  ),

                  _InfoCard(
                    title: 'Seller',
                    child: Row(
                      children: [
                        CircleAvatar(
                          child: Text(
                            product.sellerName.isNotEmpty
                                ? product.sellerName[0].toUpperCase()
                                : 'S',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.sellerName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Trust Score: ${product.sellerTrustScore}/100',
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.verified_user, color: Colors.green),
                      ],
                    ),
                  ),

                  _InfoCard(
                    title: 'Description',
                    child: Text(
                      product.description.isEmpty
                          ? 'No description provided.'
                          : product.description,
                    ),
                  ),

                  _InfoCard(
                    title: 'Marketplace Details',
                    child: Column(
                      children: [
                        _DetailRow('Category', product.categoryName),
                        _DetailRow(
                          'Stock',
                          '${product.stockQuantity} available',
                        ),
                        _DetailRow('Views', '${product.viewCount}'),
                        _DetailRow('Shares', '${product.shareCount}'),
                        _DetailRow(
                          'Delivery Risk',
                          '${product.riskEmoji} ${product.deliveryRiskLevel}',
                        ),
                        _DetailRow(
                          'Expires In',
                          '${product.daysUntilExpiry} days',
                        ),
                      ],
                    ),
                  ),

                  if (product.safeMeetupPoints.isNotEmpty)
                    _InfoCard(
                      title: 'Safe Meetup Points',
                      child: Column(
                        children: product.safeMeetupPoints.take(3).map((point) {
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.place_outlined),
                            title: Text(
                              '${point['name'] ?? 'Safe meetup point'}',
                            ),
                            subtitle: Text('${point['area'] ?? ''}'),
                          );
                        }).toList(),
                      ),
                    ),

                  _InfoCard(
                    title: 'Safety tips',
                    child: const Text(
                      'Pay securely through WeAfrica where possible. Meet in safe public places and report suspicious sellers.',
                    ),
                  ),

                  // ── Recommendation Section ──
                  RecommendationSectionWidget(
                    targetId: product.id,
                    targetType: 'product',
                    section: RecommendationSection.listingDetail,
                    label: 'You might also like',
                    seeAllRoute: '/electronics',
                  ),

                  const SizedBox(height: 90),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class _SecurePaymentCard extends StatelessWidget {
  const _SecurePaymentCard({required this.price});

  final String price;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE7F7FA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFBEEAF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.shopping_cart_checkout, color: Color(0xFF247C91)),
              SizedBox(width: 8),
              Text(
                'Buy safely with PayChangu',
                style: TextStyle(
                  color: Color(0xFF247C91),
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text('Item price: $price'),
          const SizedBox(height: 6),
          const Text(
            'Pay with Airtel Money, TNM Mpamba, card, or choose cash on delivery where available.',
            style: TextStyle(color: Color(0xFF247C91)),
          ),
        ],
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {},
      child: Column(
        children: [
          Icon(icon, color: Colors.black87, size: 30),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.black87)),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(text),
      backgroundColor: color.withOpacity(0.12),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.bold),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 18),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
