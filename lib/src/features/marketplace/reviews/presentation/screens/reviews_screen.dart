import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/reviews_provider.dart';

class ReviewsScreen extends ConsumerWidget {
  const ReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: _ReviewsAppBar(),
        body: TabBarView(
          children: [
            _MyReviewsTab(),
            _PendingReviewsTab(),
            _TrustReputationTab(),
          ],
        ),
      ),
    );
  }
}

class _ReviewsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _ReviewsAppBar();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 48);

  @override
  Widget build(BuildContext context) {
    return AppBar(leading: BackButton(), 
      title: const Text('Reviews'),
      bottom: const TabBar(
        tabs: [
          Tab(text: 'Received'),
          Tab(text: 'To Give'),
          Tab(text: 'Trust'),
        ],
      ),
    );
  }
}

class _MyReviewsTab extends ConsumerWidget {
  const _MyReviewsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(myReviewsProvider);

    return reviewsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Failed to load reviews: $error')),
      data: (reviews) {
        if (reviews.isEmpty) {
          return const _EmptyReviewState(
            icon: Icons.star_border,
            title: 'No reviews yet',
            subtitle: 'Reviews you receive from buyers and sellers will appear here.',
          );
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(myReviewsProvider),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: reviews.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, index) => _ReviewTile(review: reviews[index]),
          ),
        );
      },
    );
  }
}

class _PendingReviewsTab extends ConsumerWidget {
  const _PendingReviewsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(pendingReviewsProvider);

    return pendingAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Failed to load pending reviews: $error')),
      data: (orders) {
        if (orders.isEmpty) {
          return const _EmptyReviewState(
            icon: Icons.rate_review,
            title: 'No reviews to give',
            subtitle: 'Completed orders waiting for review will appear here.',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, index) => _PendingReviewTile(order: orders[index]),
        );
      },
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final Map<String, dynamic> review;

  const _ReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    final rating = (review['rating'] as num?)?.toInt() ?? 0;
    final comment = review['comment']?.toString() ?? '';
    final createdAt = review['created_at']?.toString() ?? '';

    return Card(
      child: ListTile(
        leading: const Icon(Icons.star),
        title: Text('${'⭐' * rating}  $rating/5'),
        subtitle: Text('$comment\n$createdAt'),
        isThreeLine: true,
      ),
    );
  }
}

class _PendingReviewTile extends StatelessWidget {
  final Map<String, dynamic> order;

  const _PendingReviewTile({required this.order});

  @override
  Widget build(BuildContext context) {
    final id = order['id']?.toString() ?? '';
    final sellerName = order['seller_name']?.toString() ?? 'Seller';

    return Card(
      child: ListTile(
        leading: const Icon(Icons.rate_review),
        title: Text('Review $sellerName'),
        subtitle: Text('Order ${id.length > 8 ? id.substring(0, 8) : id}'),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _TrustReputationTab extends StatelessWidget {
  const _TrustReputationTab();

  @override
  Widget build(BuildContext context) {
    return const _EmptyReviewState(
      icon: Icons.verified_user,
      title: 'Trust reputation',
      subtitle: 'Good reviews increase your seller trust score and marketplace visibility.',
    );
  }
}

class _EmptyReviewState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyReviewState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 72, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(subtitle, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
